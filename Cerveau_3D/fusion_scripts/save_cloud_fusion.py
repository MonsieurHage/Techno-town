# -*- coding: utf-8 -*-
import traceback
import adsk.core

LOG = r'C:\Users\hager\AppData\Local\Temp\opencode\fusion_build_log.txt'


def log(msg):
    with open(LOG, 'a', encoding='utf-8') as f:
        f.write(str(msg) + '\n')


try:
    app = adsk.core.Application.get()
    doc = app.activeDocument
    log('=== sauvegarde cloud ===')
    log('document actif : ' + doc.name)
    projects = app.data.dataProjects
    log('projets : ' + str(projects.count))
    folder = None
    for i in range(projects.count):
        prj = projects.item(i)
        log('  - ' + prj.name)
        if folder is None:
            folder = prj.rootFolder
    if folder is None:
        raise RuntimeError('Aucun projet Fusion disponible')
    ok = doc.saveAs('Cerveau_didactique', folder, 'Modele didactique du cerveau - 10 pieces emboitables', 'cerveau')
    log('saveAs renvoie ' + str(ok))
    log('SAUVEGARDE CLOUD OK')
except Exception:
    log(traceback.format_exc())
