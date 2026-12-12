# -*- coding: utf-8 -*-
import traceback
import adsk.core
import adsk.fusion

LOG = r'C:\Users\hager\AppData\Local\Temp\opencode\fusion_build_log.txt'


def log(msg):
    with open(LOG, 'a', encoding='utf-8') as f:
        f.write(str(msg) + '\n')


try:
    app = adsk.core.Application.get()
    doc = app.activeDocument
    design = adsk.fusion.Design.cast(app.activeProduct)
    log('=== verification finale ===')
    log('document : ' + doc.name)
    root = design.rootComponent
    log('corps de maillage : ' + str(root.meshBodies.count))
    for b in root.meshBodies:
        app_name = b.appearance.name if b.appearance else '(aucune)'
        log('  ' + b.name + ' | ' + app_name)
    ok = doc.save('Cerveau didactique - 10 pieces emboitables - taille reelle')
    log('sauvegarde finale : ' + str(ok))
except Exception:
    log(traceback.format_exc())
