#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
🔐 أداة توليد تراخيص التفعيل — نظام حجز مواعيد العيادات (ClinicTime)
================================================================
هذه الأداة هي "المفتاح السري" الذي تملكه أنت فقط كمزوّد. تعمل كالتالي:

1) توليد زوج مفاتيح RSA (خاص + عام):
     python license_generator.py --gen-keys

2) إصدار كود تفعيل لعيادة معينة (مرتبط بمعرّف جهازها + تاريخ انتهاء):
     python license_generator.py --license --device-id "XXXX-XXXX" --expiry 2027-12-31

3) ترخيص تجريبي جاهز لجهاز DEMO-DEVICE-001 (مدمج في التطبيق):
     python license_generator.py --demo

4) التحقق من كود موجود:
     python license_generator.py --verify "الكود هنا"

5) إدارة مشتركي العيادات (سجل محلي في subscriptions.json):
     python license_generator.py --register --device-id "ANDROID-xxx" --clinic "عيادة النور" --months 12
     python license_generator.py --list
     python license_generator.py --renew "عيادة النور" --months 12
     python license_generator.py --export-csv

آلية العمل:
- الكود = Base64URL(payload) + "." + Base64URL(signature)
- payload = JSON يحتوي: device_id, expiry, issued, plan, clinic (اختياري)
- التوقيع = RSA PKCS#1 v1.5 + SHA-256 بالمفتاح الخاص
- التطبيق يحتوي المفتاح العام فقط، فيتحقق محلياً دون إنترنت
"""

import argparse
import base64
import csv
import json
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding, rsa

HERE = Path(__file__).resolve().parent
PRIVATE_KEY_FILE = HERE / "private_key.pem"
PUBLIC_KEY_FILE = HERE / "public_key.pem"
SUBSCRIPTIONS_FILE = HERE / "subscriptions.json"

DEMO_DEVICE_ID = "DEMO-DEVICE-001"


# ---------------------------------------------------------------- helpers

def b64url_encode(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def b64url_decode(data: str) -> bytes:
    return base64.urlsafe_b64decode(data + "=" * (-len(data) % 4))


def today_utc() -> datetime:
    return datetime.now(timezone.utc)


def add_months(d: datetime, months: int) -> datetime:
    """إضافة أشهر مع التعامل مع نهاية الشهر (31 يناير + شهر = 28/29 فبراير)."""
    month = d.month - 1 + months
    year = d.year + month // 12
    month = month % 12 + 1
    day = min(d.day, [31, 29 if year % 4 == 0 and (year % 100 != 0 or year % 400 == 0) else 28,
                      31, 30, 31, 30, 31, 31, 30, 31, 30, 31][month - 1])
    return d.replace(year=year, month=month, day=day)


def public_key_to_jwk(public_key) -> dict:
    """تحويل المفتاح العام إلى صيغة JWK لاستخدامها داخل التطبيق (WebCrypto / Flutter)."""
    numbers = public_key.public_numbers()
    n_bytes = numbers.n.to_bytes((numbers.n.bit_length() + 7) // 8, "big")
    e_bytes = numbers.e.to_bytes((numbers.e.bit_length() + 7) // 8, "big")
    return {
        "kty": "RSA",
        "n": b64url_encode(n_bytes),
        "e": b64url_encode(e_bytes),
        "alg": "RS256",
        "use": "sig",
    }


# ---------------------------------------------------------------- keys

def generate_keys() -> None:
    private_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    public_key = private_key.public_key()

    PRIVATE_KEY_FILE.write_bytes(
        private_key.private_bytes(
            encoding=serialization.Encoding.PEM,
            format=serialization.PrivateFormat.PKCS8,
            encryption_algorithm=serialization.NoEncryption(),
        )
    )
    PUBLIC_KEY_FILE.write_bytes(
        public_key.public_bytes(
            encoding=serialization.Encoding.PEM,
            format=serialization.PublicFormat.SubjectPublicKeyInfo,
        )
    )
    print("✅ تم توليد المفاتيح بنجاح:")
    print(f"   🔒 المفتاح الخاص: {PRIVATE_KEY_FILE}  ← احتفظ به سرّياً ولا تشاركه أبداً")
    print(f"   🔓 المفتاح العام:  {PUBLIC_KEY_FILE}  ← يُضمَّن داخل التطبيق")
    print()
    print("🔑 المفتاح العام بصيغة JWK (الصقه داخل التطبيق):")
    print(json.dumps(public_key_to_jwk(public_key), indent=2))


def load_private_key():
    if not PRIVATE_KEY_FILE.exists():
        sys.exit(
            "❌ لم يتم العثور على المفتاح الخاص.\n"
            "   شغّل أولاً:  python license_generator.py --gen-keys"
        )
    return serialization.load_pem_private_key(
        PRIVATE_KEY_FILE.read_bytes(), password=None
    )


# ---------------------------------------------------------------- signing

def sign_license(device_id: str, expiry: str, plan: str = "سنوي",
                 clinic: str | None = None) -> str:
    private_key = load_private_key()
    payload = {
        "device_id": device_id,
        "expiry": expiry,
        "issued": today_utc().strftime("%Y-%m-%d"),
        "plan": plan,
    }
    if clinic:
        payload["clinic"] = clinic
    payload_bytes = json.dumps(
        payload, ensure_ascii=False, separators=(",", ":")
    ).encode("utf-8")
    signature = private_key.sign(
        payload_bytes, padding.PKCS1v15(), hashes.SHA256()
    )
    return b64url_encode(payload_bytes) + "." + b64url_encode(signature)


def verify_license(code: str) -> bool:
    """التحقق الكامل: التوقيع + تاريخ الانتهاء."""
    if not PUBLIC_KEY_FILE.exists():
        sys.exit("❌ لم يتم العثور على المفتاح العام.")
    public_key = serialization.load_pem_public_key(PUBLIC_KEY_FILE.read_bytes())
    try:
        payload_b64, sig_b64 = code.strip().split(".")
        payload_bytes = b64url_decode(payload_b64)
        signature = b64url_decode(sig_b64)
        public_key.verify(
            signature, payload_bytes, padding.PKCS1v15(), hashes.SHA256()
        )
    except Exception as exc:  # noqa: BLE001
        print(f"❌ التوقيع غير صحيح: {exc}")
        return False

    payload = json.loads(payload_bytes)
    print("✅ التوقيع صحيح. محتوى الترخيص:")
    print(json.dumps(payload, ensure_ascii=False, indent=2))

    expiry = payload.get("expiry")
    if expiry:
        try:
            exp_date = datetime.strptime(expiry, "%Y-%m-%d").replace(tzinfo=timezone.utc)
            days_left = (exp_date - today_utc()).days
            if days_left < 0:
                print(f"⚠️  الترخيص منتهي منذ {-days_left} يوم (انتهى في {expiry}).")
                return False
            print(f"⏳ متبقٍ على الانتهاء: {days_left} يوم")
        except ValueError:
            print("⚠️  صيغة تاريخ غير مفهومة داخل الترخيص.")
    return True


# ---------------------------------------------------------------- subscriptions registry

def load_subs() -> list[dict]:
    if SUBSCRIPTIONS_FILE.exists():
        try:
            return json.loads(SUBSCRIPTIONS_FILE.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            return []
    return []


def save_subs(subs: list[dict]) -> None:
    SUBSCRIPTIONS_FILE.write_text(
        json.dumps(subs, ensure_ascii=False, indent=2), encoding="utf-8"
    )


def register_clinic(device_id: str, clinic: str, months: int,
                    plan: str = "سنوي", expiry: str | None = None) -> str:
    """تسجيل عيادة جديدة وإصدار ترخيصها، مع حفظ السجل."""
    if expiry is None:
        expiry = add_months(today_utc(), months).strftime("%Y-%m-%d")
    code = sign_license(device_id, expiry, plan=plan, clinic=clinic)

    subs = load_subs()
    # إن وُجد سجل سابق لنفس الجهاز نحدّثه بدل التكرار
    for s in subs:
        if s["device_id"] == device_id:
            s.update({
                "clinic": clinic, "expiry": expiry, "plan": plan,
                "license": code,
                "updated": today_utc().strftime("%Y-%m-%d %H:%M"),
            })
            break
    else:
        subs.append({
            "clinic": clinic,
            "device_id": device_id,
            "plan": plan,
            "expiry": expiry,
            "license": code,
            "created": today_utc().strftime("%Y-%m-%d %H:%M"),
            "updated": today_utc().strftime("%Y-%m-%d %H:%M"),
        })
    save_subs(subs)
    return code


def cmd_register(args) -> None:
    code = register_clinic(args.device_id, args.clinic, args.months,
                           args.plan, args.expiry)
    row = next((s for s in load_subs() if s["device_id"] == args.device_id), {})
    print(f"✅ تم تسجيل: {args.clinic}")
    print(f"   📱 الجهاز: {args.device_id}")
    print(f"   📅 ينتهي في: {row.get('expiry')}")
    print()
    print("🔑 كود التفعيل (أرسله للعيادة):")
    print()
    print(code)


def cmd_list(_args) -> None:
    subs = load_subs()
    if not subs:
        print("📭 لا توجد اشتراكات مسجّلة بعد.")
        print("   سجّل أول عيادة: python license_generator.py --register --device-id ... --clinic ... --months 12")
        return
    print(f"📋 الاشتراكات المسجّلة ({len(subs)}):\n")
    print(f"{'العيادة':<22} {'الجهاز':<26} {'الانتهاء':<12} {'الأيام':<8} الحالة")
    print("-" * 88)
    for s in sorted(subs, key=lambda x: x.get("expiry", "")):
        try:
            days = (datetime.strptime(s["expiry"], "%Y-%m-%d").replace(
                tzinfo=timezone.utc) - today_utc()).days
        except Exception:  # noqa: BLE001
            days = None
        if days is None:
            status, days_txt = "؟", "-"
        elif days < 0:
            status, days_txt = "🔴 منتهي", str(days)
        elif days < 30:
            status, days_txt = "🟡 قريب الانتهاء", str(days)
        else:
            status, days_txt = "🟢 نشط", str(days)
        print(f"{s.get('clinic',''):<22} {s.get('device_id',''):<26} "
              f"{s.get('expiry',''):<12} {days_txt:<8} {status}")


def cmd_renew(args) -> None:
    subs = load_subs()
    target = None
    for s in subs:
        if args.renew in (s.get("clinic"), s.get("device_id")):
            target = s
            break
    if not target:
        sys.exit(f"❌ لا يوجد اشتراك بهذا الاسم/الجهاز: {args.renew}")

    # التجديد يبدأ من تاريخ الانتهاء الحالي إن كان مستقبلاً، وإلا من اليوم
    try:
        base = datetime.strptime(target["expiry"], "%Y-%m-%d").replace(tzinfo=timezone.utc)
    except Exception:  # noqa: BLE001
        base = today_utc()
    start = max(base, today_utc())
    new_expiry = add_months(start, args.months).strftime("%Y-%m-%d")
    target["expiry"] = new_expiry
    target["plan"] = args.plan or target.get("plan", "سنوي")
    target["license"] = sign_license(
        target["device_id"], new_expiry,
        plan=target["plan"], clinic=target.get("clinic"),
    )
    target["updated"] = today_utc().strftime("%Y-%m-%d %H:%M")
    save_subs(subs)

    print(f"✅ تم تجديد: {target.get('clinic')}")
    print(f"   📅 تاريخ الانتهاء الجديد: {new_expiry}")
    print()
    print("🔑 كود التفعيل الجديد (أرسله للعيادة):")
    print()
    print(target["license"])


def cmd_export_csv(_args) -> None:
    subs = load_subs()
    if not subs:
        sys.exit("📭 لا توجد اشتراكات للتصدير.")
    out = HERE / "subscriptions.csv"
    with out.open("w", newline="", encoding="utf-8-sig") as f:
        writer = csv.DictWriter(
            f, fieldnames=["clinic", "device_id", "plan", "expiry", "created", "updated", "license"],
            extrasaction="ignore",
        )
        writer.writeheader()
        writer.writerows(subs)
    print(f"✅ تم التصدير إلى: {out}")


# ---------------------------------------------------------------- main

def main() -> None:
    parser = argparse.ArgumentParser(
        description="أداة توليد تراخيص تفعيل نظام حجز مواعيد العيادات"
    )
    parser.add_argument("--gen-keys", action="store_true",
                        help="توليد زوج مفاتيح RSA جديد (خاص/عام)")
    parser.add_argument("--license", action="store_true",
                        help="توليد كود تفعيل لجهاز معين (بدون حفظ في السجل)")
    parser.add_argument("--device-id",
                        help="معرّف الجهاز (Device ID) الظاهر في تطبيق العيادة")
    parser.add_argument("--expiry",
                        help="تاريخ انتهاء الاشتراك بالصيغة YYYY-MM-DD")
    parser.add_argument("--plan", default="سنوي",
                        help="نوع الخطة (افتراضي: سنوي)")
    parser.add_argument("--clinic",
                        help="اسم العيادة (للتسجيل في السجل)")
    parser.add_argument("--months", type=int, default=12,
                        help="مدة الاشتراك بالأشهر (افتراضي: 12)")
    parser.add_argument("--demo", action="store_true",
                        help="توليد ترخيص تجريبي لجهاز DEMO-DEVICE-001")
    parser.add_argument("--verify", metavar="CODE",
                        help="التحقق من صحة كود تفعيل موجود")
    parser.add_argument("--register", action="store_true",
                        help="تسجيل عيادة جديدة وإصدار ترخيصها وحفظها في السجل")
    parser.add_argument("--list", action="store_true",
                        help="عرض كل الاشتراكات المسجّلة وحالتها")
    parser.add_argument("--renew", metavar="CLINIC_OR_DEVICE",
                        help="تجديد اشتراك عيادة (بالاسم أو معرّف الجهاز)")
    parser.add_argument("--export-csv", action="store_true",
                        help="تصدير الاشتراكات إلى ملف CSV")
    args = parser.parse_args()

    if args.gen_keys:
        generate_keys()
    elif args.demo:
        expiry = (today_utc() + timedelta(days=365)).strftime("%Y-%m-%d")
        code = sign_license(DEMO_DEVICE_ID, expiry, plan="تجريبي")
        (HERE / "demo_license.txt").write_text(code, encoding="utf-8")
        print(f"🎁 تم توليد ترخيص تجريبي ينتهي في {expiry}")
        print(f"   محفوظ في: {HERE / 'demo_license.txt'}")
        print()
        print(code)
    elif args.license:
        if not args.device_id or not args.expiry:
            sys.exit("❌ يجب تمرير --device-id و --expiry مع --license")
        try:
            datetime.strptime(args.expiry, "%Y-%m-%d")
        except ValueError:
            sys.exit("❌ صيغة التاريخ غير صحيحة. استخدم YYYY-MM-DD مثل: 2027-12-31")
        code = sign_license(args.device_id, args.expiry, args.plan, args.clinic)
        print("🔑 كود التفعيل (أرسله للعيادة لتلصقه في التطبيق):")
        print()
        print(code)
    elif args.register:
        if not args.device_id or not args.clinic:
            sys.exit("❌ يجب تمرير --device-id و --clinic مع --register")
        if args.expiry:
            try:
                datetime.strptime(args.expiry, "%Y-%m-%d")
            except ValueError:
                sys.exit("❌ صيغة التاريخ غير صحيحة. استخدم YYYY-MM-DD")
        cmd_register(args)
    elif args.list:
        cmd_list(args)
    elif args.renew:
        cmd_renew(args)
    elif args.export_csv:
        cmd_export_csv(args)
    elif args.verify:
        verify_license(args.verify)
    else:
        parser.print_help()


if __name__ == "__main__":
    main()
