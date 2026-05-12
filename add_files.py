from pbxproj import XcodeProject
import os

proj_path = 'Dewy.xcodeproj/project.pbxproj'
project = XcodeProject.load(proj_path)

base = '/Volumes/ORICO-APFS/app/20260512/Dewy/Dewy/Dewy'

swift_files = []
for root, dirs, files in os.walk(base):
    for f in files:
        if f.endswith('.swift'):
            full = os.path.join(root, f)
            rel = os.path.relpath(full, base)
            swift_files.append(rel)

resource_files = []
for root, dirs, files in os.walk(base):
    for f in files:
        if f.endswith('.json'):
            full = os.path.join(root, f)
            rel = os.path.relpath(full, base)
            resource_files.append(rel)

existing = set()
for obj in project.objects.get_objects_in_section('PBXFileReference'):
    path = obj['path'] if 'path' in obj else None
    if path:
        existing.add(path)

added_swift = 0
added_res = 0

for sf in swift_files:
    if sf not in existing:
        project.add_file(sf, parent='6AB17D862FB2A7D200610E43')
        added_swift += 1

for rf in resource_files:
    if rf not in existing:
        project.add_file(rf, parent='6AB17D862FB2A7D200610E43')
        added_res += 1

project.save()
print(f'Added {added_swift} Swift files, {added_res} resource files')
