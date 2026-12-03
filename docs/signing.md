# Release signing

Keystore: `android/app/upload-keystore.jks`, alias `upload`, generated with keytool; it and `android/key.properties` are gitignored.

The APK is signed with APK Signature Scheme v2 only (minSdk ≥ 24), so `keytool -printcert -jarfile` reports "Not a signed jar file". The certificate is printed from the keystore and the APK signer is checked with apksigner; the SHA-256 values match.

```
$ keytool -exportcert -rfc -keystore android/app/upload-keystore.jks -alias upload | keytool -printcert
Owner: CN=Daniyar Munsyzbayev, O=kz.daniyar, C=KZ
Issuer: CN=Daniyar Munsyzbayev, O=kz.daniyar, C=KZ
Serial number: b4bf918b02474fd5
Valid from: Thu Dec 03 15:23:00 GMT+05:00 2026 until: Mon Apr 20 15:23:00 GMT+05:00 2054
	 SHA1: D6:99:92:CC:4A:39:B3:DC:FB:34:56:55:C7:2E:B4:0C:C2:45:AB:EF
	 SHA256: 8E:EB:E5:87:48:05:72:F9:22:0B:C8:B9:84:71:31:9E:30:8D:1E:37:38:18:B5:9E:4C:88:60:62:E8:95:1A:97
Signature algorithm name: SHA384withRSA
```

```
$ apksigner verify --verbose --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
Verified using v2 scheme (APK Signature Scheme v2): true
Signer #1 certificate DN: CN=Daniyar Munsyzbayev, O=kz.daniyar, C=KZ
Signer #1 certificate SHA-256 digest: 8eebe587480572f9220bc8b98471319e308d1e373818b59e4c886062e8951a97
```
