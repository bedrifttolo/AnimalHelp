import pathlib,json,subprocess
with open('docs/DEPENDENCIES.md','w') as out:
 print('# Kilder og avgrensning\n\n22.12.2026. Følgende HEAD-referanser er kartlagt via GitHub og README. Ingen klientkode, demo eller betalingsbro kopiert. Full sikkerhets- og lisensrevisjon gjenstår.\n',file=out)
 for repo in ['godotengine/godot-demo-projects','heroiclabs/nakama','heroiclabs/nakama-godot','godot-sdk-integrations/godot-google-play-billing']:
  data=json.loads(pathlib.Path('.local/'+repo.split('/')[1]+'.json').read_text())
  print('- https://github.com/'+repo+'/tree/'+data['sha'],file=out)
 print('\n## Lokale verktøy\n',file=out)
 for image in ['registry.heroiclabs.com/heroiclabs/nakama:3.27.0','postgres:16.6-alpine']:
  print('-',image,subprocess.check_output(['docker','image','inspect',image,'--format','{{index .RepoDigests 0}}'],text=True).strip(),file=out)
 print('''
- https://github.com/godotengine/godot/tree/4.5.1-stable • f62fdbde1 • MIT. Motor og eksportmaler fra godot-builds. SHA-512 sjekket. Lokal simulator kompileres fra kildekode, uendret motorkode. Se THIRD_PARTY_NOTICES og GODOT-COPYRIGHT.txt.
- Blender 5.2.2 LTS d13f752e3b9c, GPL, verktøy. Egne skript i tools/blender. https://www.blender.org/
- https://github.com/microsoft/TypeScript • 5.8.3 Apache-2.0, kompilator. Lås i package-lock.json.
- Android-prosjekt genereres fra android_source.zip. Tilpasninger til manifest og SDK i tools/studio.sh. Lokale Gradle-avhengigheter krever egen revisjon før distribusjon.
- Originale lyder med tools/audio.py. Bildene er generert for prosjektet. Ingen referansebilder distribuert. Godots standardfont. Ingen eksterne dyredata eller kliniske råd.
- Kildene i BRIEF §16 er kontrollpunkter før lansering. Ingen juridisk, veterinærfaglig eller butikkmessig godkjenning er gitt.
''',file=out)
