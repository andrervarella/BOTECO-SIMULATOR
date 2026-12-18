#!/usr/bin/env python3
"""Assina um APK com o APK Signature Scheme v2 (RSA 2048 + SHA-256), sem Android SDK.
Uso: sign_apk_v2.py entrada.apk saida.apk [chave.pem]
Gera uma chave/certificado de teste se não existir. Só para builds de TESTE."""
import struct, hashlib, sys, os, datetime
from cryptography import x509
from cryptography.x509.oid import NameOID
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import rsa, padding

def lp(b): return struct.pack('<I', len(b)) + b

def load_key(path):
    if os.path.exists(path):
        data = open(path, 'rb').read()
        key = serialization.load_pem_private_key(data.split(b'-----BEGIN CERTIFICATE-----')[0], None)
        cert = x509.load_pem_x509_certificate(b'-----BEGIN CERTIFICATE-----' + data.split(b'-----BEGIN CERTIFICATE-----')[1])
        return key, cert
    key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, 'Boteco Simulator Teste')])
    now = datetime.datetime(2026, 1, 1)
    cert = (x509.CertificateBuilder().subject_name(name).issuer_name(name).public_key(key.public_key())
            .serial_number(x509.random_serial_number()).not_valid_before(now)
            .not_valid_after(now + datetime.timedelta(days=365 * 30)).sign(key, hashes.SHA256()))
    with open(path, 'wb') as f:
        f.write(key.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8, serialization.NoEncryption()))
        f.write(cert.public_bytes(serialization.Encoding.PEM))
    return key, cert

def chunks_digest(sections):
    digests = []
    for sec in sections:
        for i in range(0, len(sec), 1 << 20):
            c = sec[i:i + (1 << 20)]
            digests.append(hashlib.sha256(b'\xa5' + struct.pack('<I', len(c)) + c).digest())
    return hashlib.sha256(b'\x5a' + struct.pack('<I', len(digests)) + b''.join(digests)).digest()

def main():
    src, dst = sys.argv[1], sys.argv[2]
    keyp = sys.argv[3] if len(sys.argv) > 3 else os.path.join(os.path.dirname(dst), 'chave-teste.pem')
    apk = open(src, 'rb').read()
    eocd = apk.rfind(b'PK\x05\x06')
    assert eocd >= 0, 'EOCD não encontrado'
    cd_size, cd_off = struct.unpack('<II', apk[eocd + 12:eocd + 20])
    assert apk[cd_off - 16:cd_off] != b'APK Sig Block 42', 'APK já assinado'
    entries, cd, eocd_b = apk[:cd_off], apk[cd_off:cd_off + cd_size], apk[eocd:]
    digest = chunks_digest([entries, cd, eocd_b])
    key, cert = load_key(keyp)
    ALG = 0x0103  # RSASSA-PKCS1-v1_5 + SHA2-256
    cert_der = cert.public_bytes(serialization.Encoding.DER)
    signed_data = lp(lp(struct.pack('<I', ALG) + lp(digest))) + lp(lp(cert_der)) + lp(b'')
    sig = key.sign(signed_data, padding.PKCS1v15(), hashes.SHA256())
    pub = key.public_key().public_bytes(serialization.Encoding.DER, serialization.PublicFormat.SubjectPublicKeyInfo)
    signer = lp(signed_data) + lp(lp(struct.pack('<I', ALG) + lp(sig))) + lp(pub)
    v2 = lp(lp(signer))
    pair = struct.pack('<Q', 4 + len(v2)) + struct.pack('<I', 0x7109871a) + v2
    size = len(pair) + 8 + 16
    block = struct.pack('<Q', size) + pair + struct.pack('<Q', size) + b'APK Sig Block 42'
    new_eocd = eocd_b[:16] + struct.pack('<I', cd_off + len(block)) + eocd_b[20:]
    open(dst, 'wb').write(entries + block + cd + new_eocd)
    print('assinado:', dst, len(entries + block + cd + new_eocd), 'bytes; SHA-256 cert:', hashlib.sha256(cert_der).hexdigest()[:16])

if __name__ == '__main__':
    main()
