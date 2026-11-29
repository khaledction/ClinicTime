/* اختبار التحقق من التوقيع — نفس الكود المستخدم داخل التطبيق تماماً */
const { webcrypto } = require("crypto");

const PUBLIC_JWK = {
  "kty": "RSA",
  "n": "nzCfFQXPg4yC9Xa2MzkGRuSWAZ_vMgLDW-wIywdBGB8BmCGfp1U8e1tmvT8J3v4nwjer7Fah4o_xZfIhzpJA0CMKUbrlFrgbXTg_RF2XWasOltXZcwAX2tf2RRdUPZknFkTkxP0J8FTtKrY-7E_mZRgUTMvDgs4vfoDr6JEEsqltrCqUTuWvsU1G94Tbez41QPF1fyH-X3qQXcgWNJh2lV0zm2y2rw9EooWKftujMxBNT_B_zC3ow5ALrf7VGRbRgnV8cMoBQyjUHSYSstQDKOycv34Z1YOA0yqSx-2y9_IQWDEyZfP7BiW6_Xn4zSBlLwnU5bz5faz6O1DWnPRKMw",
  "e": "AQAB",
  "alg": "RS256",
  "use": "sig"
};
const DEMO_CODE = "eyJkZXZpY2VfaWQiOiJERU1PLURFVklDRS0wMDEiLCJleHBpcnkiOiIyMDI3LTExLTI4IiwiaXNzdWVkIjoiMjAyNi0xMS0yOCIsInBsYW4iOiLYqtis2LHZitio2YoifQ.PzKwTmQ7BSlF2e1mEYJN_fMgqDdILprlHoXQWVF1xBSfJL86Eqf5w35kCpQHgw8Ifeb9zGtjwJv7ZLrWmSwzgg_Lkq6Lpazm-MY66BoaiGXpEjvQsEWoBeP8tIkkOPSsHfl0q1KZmuRdumHudXbKWrZibOHIJ55yUg74qDcqm1Erd39BqZ1bB0nLUCcJDvLWhBs12zamislZ3vYCzQBmFMUPvYyHBNW9dPI98lJXDg2Ok6nPRarygLIrrUYgZcOIyFgGpcGLevXw1Mouh4uHR89lFDrSyK2SGcj07mxyC6B5b4OPfLYUkl6sjsq5uRQP4QWTzRVtXLOs7yKhsgHsww";

/* ---- نسخة مطابقة لدوال التطبيق ---- */
function b64urlToBytes(s) {
  s = String(s).replace(/-/g, "+").replace(/_/g, "/");
  while (s.length % 4) s += "=";
  const bin = Buffer.from(s, "base64");
  return new Uint8Array(bin);
}
function bytesToBigInt(bytes) {
  let v = 0n;
  for (const b of bytes) v = (v << 8n) | BigInt(b);
  return v;
}
function bigIntToBytes(v, len) {
  const hex = v.toString(16).padStart(len * 2, "0");
  const out = new Uint8Array(len);
  for (let i = 0; i < len; i++) out[i] = parseInt(hex.substr(i * 2, 2), 16);
  return out;
}
function modPow(base, exp, mod) {
  let result = 1n; base %= mod;
  while (exp > 0n) {
    if (exp & 1n) result = (result * base) % mod;
    base = (base * base) % mod;
    exp >>= 1n;
  }
  return result;
}
function hexToBytes(hex) {
  const out = new Uint8Array(hex.length / 2);
  for (let i = 0; i < out.length; i++) out[i] = parseInt(hex.substr(i * 2, 2), 16);
  return out;
}
const SHA256_K = [
  0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
  0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
  0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
  0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
  0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
  0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
  0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
  0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2
];
function sha256Bytes(msg) {
  const bitLen = msg.length * 8;
  const total = msg.length + 1 + ((64 - ((msg.length + 9) % 64)) % 64) + 8;
  const m = new Uint8Array(total);
  m.set(msg); m[msg.length] = 0x80;
  const dv = new DataView(m.buffer);
  dv.setUint32(total - 4, bitLen >>> 0);
  dv.setUint32(total - 8, Math.floor(bitLen / 4294967296));
  let h0=0x6a09e667,h1=0xbb67ae85,h2=0x3c6ef372,h3=0xa54ff53a,
      h4=0x510e527f,h5=0x9b05688c,h6=0x1f83d9ab,h7=0x5be0cd19;
  const w = new Uint32Array(64);
  const rotr = (x, n) => (x >>> n) | (x << (32 - n));
  for (let off = 0; off < total; off += 64) {
    for (let i = 0; i < 16; i++) w[i] = dv.getUint32(off + i * 4);
    for (let i = 16; i < 64; i++) {
      const s0 = rotr(w[i-15],7) ^ rotr(w[i-15],18) ^ (w[i-15] >>> 3);
      const s1 = rotr(w[i-2],17) ^ rotr(w[i-2],19) ^ (w[i-2] >>> 10);
      w[i] = (w[i-16] + s0 + w[i-7] + s1) | 0;
    }
    let a=h0,b=h1,c=h2,d=h3,e=h4,f=h5,g=h6,h=h7;
    for (let i = 0; i < 64; i++) {
      const S1 = rotr(e,6) ^ rotr(e,11) ^ rotr(e,25);
      const ch = (e & f) ^ (~e & g);
      const t1 = (h + S1 + ch + SHA256_K[i] + w[i]) | 0;
      const S0 = rotr(a,2) ^ rotr(a,13) ^ rotr(a,22);
      const maj = (a & b) ^ (a & c) ^ (b & c);
      const t2 = (S0 + maj) | 0;
      h=g; g=f; f=e; e=(d+t1)|0; d=c; c=b; b=a; a=(t1+t2)|0;
    }
    h0=(h0+a)|0; h1=(h1+b)|0; h2=(h2+c)|0; h3=(h3+d)|0;
    h4=(h4+e)|0; h5=(h5+f)|0; h6=(h6+g)|0; h7=(h7+h)|0;
  }
  const out = new Uint8Array(32);
  const odv = new DataView(out.buffer);
  [h0,h1,h2,h3,h4,h5,h6,h7].forEach((v, i) => odv.setUint32(i * 4, v >>> 0));
  return out;
}
function verifyRSAFallback(dataBytes, sigBytes) {
  const n = bytesToBigInt(b64urlToBytes(PUBLIC_JWK.n));
  const e = bytesToBigInt(b64urlToBytes(PUBLIC_JWK.e));
  const k = Math.ceil(n.toString(2).length / 8);
  const s = bytesToBigInt(sigBytes);
  if (s >= n) return false;
  const em = bigIntToBytes(modPow(s, e, n), k);
  const hash = sha256Bytes(dataBytes);
  const prefix = hexToBytes("3031300d060960864801650304020105000420");
  const psLen = k - prefix.length - hash.length - 3;
  if (psLen < 8) return false;
  const expected = new Uint8Array(k);
  expected[0] = 0x00; expected[1] = 0x01;
  expected.fill(0xff, 2, 2 + psLen);
  expected[2 + psLen] = 0x00;
  expected.set(prefix, 3 + psLen);
  expected.set(hash, 3 + psLen + prefix.length);
  for (let i = 0; i < k; i++) if (expected[i] !== em[i]) return false;
  return true;
}

(async () => {
  const [p, s] = DEMO_CODE.split(".");
  const payloadBytes = b64urlToBytes(p);
  const sigBytes = b64urlToBytes(s);
  console.log("📦 محتوى الترخيص:", new TextDecoder().decode(payloadBytes));

  // 1) WebCrypto
  const key = await webcrypto.subtle.importKey("jwk", PUBLIC_JWK,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["verify"]);
  const wc = await webcrypto.subtle.verify({ name: "RSASSA-PKCS1-v1_5" }, key, sigBytes, payloadBytes);
  console.log("1️⃣  WebCrypto verify        :", wc ? "✅ صحيح" : "❌ فشل");

  // 2) الطريقة الاحتياطية
  const fb = verifyRSAFallback(payloadBytes, sigBytes);
  console.log("2️⃣  Fallback (BigInt+SHA256):", fb ? "✅ صحيح" : "❌ فشل");

  // 3) عبث بالبيانات (تغيير حرف في التاريخ)
  const tampered = new Uint8Array(payloadBytes);
  tampered[tampered.length - 5] ^= 0x01;
  console.log("3️⃣  بيانات معبث بها (Fallback):", verifyRSAFallback(tampered, sigBytes) ? "❌ قُبِل (خطأ!)" : "✅ رُفِض كما يجب");

  // 4) توقيع عشوائي
  const fakeSig = new Uint8Array(sigBytes); fakeSig[10] ^= 0xff;
  console.log("4️⃣  توقيع مزوّر (Fallback)     :", verifyRSAFallback(payloadBytes, fakeSig) ? "❌ قُبِل (خطأ!)" : "✅ رُفِض كما يجب");

  // 5) SHA-256 مقابل Node الأصلي
  const crypto = require("crypto");
  const mine = Buffer.from(sha256Bytes(new TextEncoder().encode("test-vector-123"))).toString("hex");
  const real = crypto.createHash("sha256").update("test-vector-123").digest("hex");
  console.log("5️⃣  SHA-256 نقي يطابق Node    :", mine === real ? "✅ متطابق" : "❌ مختلف: " + mine + " vs " + real);
})();
