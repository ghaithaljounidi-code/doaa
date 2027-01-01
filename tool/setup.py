#!/usr/bin/env python3
"""يولّد مجلدي ios و android ثم يضيف الصلاحيات. شغّله مرة من جذر المشروع."""
import pathlib
import plistlib
import re
import shutil
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
NAME = "أثر الدعاء"


def run(*command):
    subprocess.run(command, cwd=ROOT, check=True)


run("flutter", "create", ".", "--platforms=ios,android",
    "--org", "com.digitalsolution", "--project-name", "athar_alduaa")

# iOS
plist_path = ROOT / "ios/Runner/Info.plist"
plist = plistlib.loads(plist_path.read_bytes())
plist.update({
    "CFBundleDisplayName": NAME,
    "CFBundleDevelopmentRegion": "ar",
    "CFBundleLocalizations": ["ar"],
    "NSPhotoLibraryAddUsageDescription": "لحفظ بطاقة الدعاء في ألبوم الصور.",
    "NSPhotoLibraryUsageDescription": "يحتاج التطبيق إذن الصور فقط لحفظ بطاقة الدعاء التي تصممها في ألبومك.",
    "ITSAppUsesNonExemptEncryption": False,
})
plist_path.write_bytes(plistlib.dumps(plist))

# ملف الخصوصية: يُنسخ ويُضاف إلى مشروع Xcode
shutil.copy(ROOT / "ios_extra/PrivacyInfo.xcprivacy", ROOT / "ios/Runner/PrivacyInfo.xcprivacy")
project_path = ROOT / "ios/Runner.xcodeproj/project.pbxproj"
project = project_path.read_text(encoding="utf-8")
if "PrivacyInfo.xcprivacy" not in project:
    ref, build = "AA11BB22CC33DD44EE550001", "AA11BB22CC33DD44EE550002"

    def insert(pattern, line):
        global project
        project, count = re.subn(pattern, lambda m: m.group(0) + line, project, count=1, flags=re.S)
        assert count == 1, "أضف PrivacyInfo.xcprivacy يدوياً إلى Runner من Xcode"

    insert(r"/\* Begin PBXBuildFile section \*/\n",
           f"\t\t{build} /* PrivacyInfo.xcprivacy in Resources */ = {{isa = PBXBuildFile; fileRef = {ref}; }};\n")
    insert(r"/\* Begin PBXFileReference section \*/\n",
           f"\t\t{ref} /* PrivacyInfo.xcprivacy */ = {{isa = PBXFileReference; lastKnownFileType = text.xml; "
           f"path = PrivacyInfo.xcprivacy; sourceTree = \"<group>\"; }};\n")
    insert(r"97C146F01CF9000F007C117D /\* Runner \*/ = \{.*?children = \(\n", f"\t\t\t\t{ref},\n")
    insert(r"97C146EC1CF9000F007C117D /\* Resources \*/ = \{.*?files = \(\n", f"\t\t\t\t{build},\n")
    project_path.write_text(project, encoding="utf-8")

# آيفون فقط (يغني عن لقطات iPad في المتجر)
project = project_path.read_text(encoding="utf-8")
project_path.write_text(
    re.sub(r'TARGETED_DEVICE_FAMILY = "1,2";', 'TARGETED_DEVICE_FAMILY = 1;', project),
    encoding="utf-8")

# الأيقونات
shutil.copytree(ROOT / "store/icons/AppIcon.appiconset",
                ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset", dirs_exist_ok=True)
shutil.copytree(ROOT / "store/icons/android",
                ROOT / "android/app/src/main/res", dirs_exist_ok=True)

# Android
manifest_path = ROOT / "android/app/src/main/AndroidManifest.xml"
manifest = manifest_path.read_text(encoding="utf-8")
if "WRITE_EXTERNAL_STORAGE" not in manifest:
    permission = ('    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"\n'
                  '        android:maxSdkVersion="29" />\n')
    manifest = manifest.replace("    <application", permission + "    <application", 1)
    manifest = manifest.replace(
        "<application", '<application\n        android:requestLegacyExternalStorage="true"', 1)
manifest = manifest.replace('android:label="athar_alduaa"', f'android:label="{NAME}"')
assert "WRITE_EXTERNAL_STORAGE" in manifest and "requestLegacyExternalStorage" in manifest
# AdMob (بناء أندرويد فقط: تُضاف الحزمة في مسار العمل)
if "google_mobile_ads" in (ROOT / "pubspec.yaml").read_text(encoding="utf-8") and "APPLICATION_ID" not in manifest:
    assert "</application>" in manifest
    manifest = manifest.replace("</application>", '''    <meta-data
            android:name="com.google.android.gms.ads.APPLICATION_ID"
            android:value="ca-app-pub-9282932024603879~4692697973" />
    </application>''', 1)
manifest_path.write_text(manifest, encoding="utf-8")

# توقيع إصدار أندرويد: من متغيرات البيئة فقط (لا يُحفظ أي مفتاح في المستودع)
gradle_path = ROOT / "android/app/build.gradle.kts"
gradle = gradle_path.read_text(encoding="utf-8")
if "ATHAR_KEYSTORE_PATH" not in gradle:
    signing = '''    signingConfigs {
        System.getenv("ATHAR_KEYSTORE_PATH")?.let { path ->
            create("upload") {
                storeFile = file(path)
                storePassword = System.getenv("ATHAR_KEYSTORE_PASSWORD")
                keyAlias = "athar"
                keyPassword = System.getenv("ATHAR_KEYSTORE_PASSWORD")
            }
        }
    }

    buildTypes {'''
    assert "    buildTypes {" in gradle and 'signingConfigs.getByName("debug")' in gradle
    gradle = gradle.replace("    buildTypes {", signing, 1).replace(
        'signingConfigs.getByName("debug")',
        'signingConfigs.findByName("upload") ?: signingConfigs.getByName("debug")')
    gradle_path.write_text(gradle, encoding="utf-8")

# خلل في أداة lint مع إضافة webview (تابعة للإعلانات): نعطّل فحص lintVital أثناء البناء
root_gradle = ROOT / "android/build.gradle.kts"
text = root_gradle.read_text(encoding="utf-8")
if "lintVital" not in text:
    root_gradle.write_text(text + '''
subprojects {
    tasks.matching { it.name.startsWith("lintVital") }.configureEach { enabled = false }
}
''', encoding="utf-8")

run("flutter", "pub", "get")
print("جاهز. شغّل: flutter run")
