#!/usr/bin/env python3
"""Bundle only individually reviewed demonstrations; copy original bytes unchanged."""
import argparse,hashlib,json,shutil
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('cache',type=Path);args=parser.parse_args()
review_path=Path(__file__).with_name('media-review.json');review=json.loads(review_path.read_text())
catalog_path=ROOT/'native-ios/Resources/exercise-catalog.json';catalog=json.loads(catalog_path.read_text());by_id={r['id']:r for r in catalog}
licenses={1:('CC BY-SA 3.0','https://creativecommons.org/licenses/by-sa/3.0/'),2:('CC BY-SA 4.0','https://creativecommons.org/licenses/by-sa/4.0/')}
for item in review['selected']:
 row=by_id[item['exerciseID']];assets=[]
 for index,image in enumerate(item['images']):
  meta=image['metadata'];assert meta['license_author'] in ['Everkinetic','cshep442','utkb']
  assert meta['license'] in licenses and not meta['is_ai_generated']
  filename=Path(image.get('filename') or image['path']).name;source=args.cache/filename
  assert hashlib.sha256(source.read_bytes()).hexdigest()==image['sha256'],filename
  header=source.read_bytes()
  extension='png' if header.startswith(b'\x89PNG\r\n\x1a\n') else 'jpg' if header.startswith(b'\xff\xd8\xff') else None
  assert extension, filename
  asset_filename='demonstration.'+extension
  asset=f"exercise-demo-{item['exerciseID']}-{index+1}"
  dest=ROOT/'native-ios/Resources/LogbookAssets.xcassets'/(asset+'.imageset');dest.mkdir(exist_ok=True)
  shutil.copyfile(source,dest/asset_filename)
  (dest/'Contents.json').write_text(json.dumps({'images':[{'filename':asset_filename,'idiom':'universal'}],'info':{'author':'xcode','version':1}},indent=2)+'\n')
  assets.append(asset)
  image['filename']=filename;image.pop('path',None)
 row['demonstrationAssets']=assets
 row['demonstrationAsset']=assets[-1] # Thumbnail shows the working position.
 if not row.get('attribution'):
  origin='https://github.com/jacksonpjwilson-dev/logbook-v2/blob/31bf96153537418cadfbe73a30c0c21a2b28b108/native-ios/Resources/exercise-catalog.json'
  row['attribution']={'sourceURL':origin,'author':'Logbook contributors','license':'Original Logbook exercise notes','licenseURL':origin}
 first=item['images'][0]['metadata'];license_name,license_url=licenses[first['license']]
 row['attribution'].update(imageAuthor=first['license_author'],imageLicense=license_name,imageLicenseURL=license_url,imageSourceURL=first['image'])
catalog_path.write_text(json.dumps(catalog,indent=2,ensure_ascii=False)+'\n')
review_path.write_text(json.dumps(review,indent=2)+'\n')
print(f"{len(review['selected'])}/{len(catalog)} exercises with reviewed demonstrations; {len(catalog)-len(review['selected'])} without. No substituted generic bodies.")
