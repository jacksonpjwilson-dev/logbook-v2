#!/usr/bin/env python3
"""Reproduce reviewed catalog additions from JSON only, never upstream images.

The upstream dataset explicitly dedicates JSON under the Unlicense. Its image
rights are unresolved: no URL from its `images` field is read or downloaded.
Existing builtin IDs and definitions remain in place.
"""
import argparse, hashlib, json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CONFIG = json.loads(Path(__file__).with_name('selection.json').read_text())
MUSCLES = {'abdominals':'Abdominals','abductors':'Hip abductors','adductors':'Hip adductors',
'biceps':'Biceps','calves':'Calves','chest':'Chest','forearms':'Forearms','glutes':'Glutes',
'hamstrings':'Hamstrings','lats':'Lats','lower back':'Lower back','middle back':'Upper back',
'neck':'Neck','quadriceps':'Quadriceps','shoulders':'Shoulders','traps':'Traps','triceps':'Triceps'}
EQUIPMENT = {'body only':'Bodyweight','bands':'Bands','barbell':'Barbell','dumbbell':'Dumbbell',
'kettlebells':'Kettlebell','cable':'Cable','machine':'Machine','medicine ball':'Medicine ball',
'exercise ball':'Stability ball','e-z curl bar':'EZ-bar','foam roll':'Foam roller','other':'Other'}
OVERRIDES = json.loads(Path(__file__).with_name('overrides.json').read_text())
DURATION = {'Stomach_Vacuum','Plate_Pinch','Isometric_Neck_Exercise_-_Front_And_Back','Childs_Pose'}

def additions(raw):
    assert hashlib.sha256(raw).hexdigest() == CONFIG['sourceSHA256'], 'Source differs from reviewed immutable snapshot'
    by_id = {row['id']: row for row in json.loads(raw)}
    result = []
    for identity in CONFIG['selectedIDs']:
        source = by_id[identity]
        assert source['instructions'] and source['primaryMuscles'], identity
        primary = [MUSCLES[m] for m in source['primaryMuscles']]
        equipment = EQUIPMENT[source['equipment']]
        mode = 'weight-reps'
        if source['category'] in ['stretching','cardio'] or identity in DURATION: mode = 'duration'
        elif equipment in ['Bodyweight','Bands'] or source['category'] == 'plyometrics': mode = 'reps'
        if identity == 'Rope_Climb': mode = 'duration'
        # Original complete technique text, not scraped photographs or generic bodies.
        result.append({'id':'catalog-v2-'+identity.lower().replace('_','-'), 'name':source['name'],
            'group':primary[0], 'secondary':[MUSCLES[m] for m in source['secondaryMuscles']],
            'equipment':equipment, 'description':'\n\n'.join(source['instructions']),
            'isCustom':False, 'trackingMode':mode, 'aliases':[], 'primaryMuscles':primary,
            'attribution':{'sourceURL':f"https://github.com/yuhonas/free-exercise-db/blob/{CONFIG['sourceRevision']}/exercises/{identity}.json",
                'author':'free-exercise-db contributors; adapted from wrkout/exercises.json',
                'license':'The Unlicense — exercise JSON only',
                'licenseURL':f"https://github.com/yuhonas/free-exercise-db/blob/{CONFIG['sourceRevision']}/LICENSE"}})
    for row, identity in zip(result, CONFIG['selectedIDs']):
        row.update(OVERRIDES.get(identity, {}))
        row['group'] = row['primaryMuscles'][0]
        variants = [source_name for source_name in [by_id[identity]['name'], row['name'].replace('Dumbbell', 'DB').replace('Kettlebell', 'KB')] if source_name.casefold() != row['name'].casefold()]
        row['aliases'] = sorted(set(row.get('aliases', []) + variants))
        row['secondary'] = [m for m in row['secondary'] if m not in row['primaryMuscles']]
    assert len({x['id'] for x in result}) == len(result)
    assert len({x['name'].casefold() for x in result}) == len(result)
    return result

if __name__ == '__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source_json',type=Path,help='Previously downloaded immutable JSON snapshot')
    parser.add_argument('--output',type=Path,required=True,help='Candidate additions only; never overwrite the canonical catalog automatically')
    args=parser.parse_args()
    data=additions(args.source_json.read_bytes())
    args.output.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n')
    print(f'{len(data)} candidate additions; no images included. Merge only after duplicate and metadata review.')
