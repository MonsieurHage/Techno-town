# -*- coding: utf-8 -*-
"""Applique une couleur par lobe aux corps de maillage du document actif."""
import traceback
import adsk.core
import adsk.fusion

LOG = r'C:\Users\hager\AppData\Local\Temp\opencode\fusion_build_log.txt'

BASE_COLORS = {
    'Frontal': (70, 130, 220),
    'Parietal': (70, 185, 120),
    'Temporal': (235, 155, 60),
    'Occipital': (155, 105, 205),
    'Cervelet': (210, 80, 80),
    'Tronc': (150, 155, 165),
}


def log(msg):
    with open(LOG, 'a', encoding='utf-8') as f:
        f.write(str(msg) + '\n')


try:
    app = adsk.core.Application.get()
    design = adsk.fusion.Design.cast(app.activeProduct)
    doc = app.activeDocument
    root = design.rootComponent
    log('=== couleurs ===')

    # L'interface est en francais : la 1re bibliotheque est celle des apparences
    lib = app.materialLibraries.item(0)
    if not lib:
        raise RuntimeError('Bibliotheque d appareances introuvable')

    source = lib.appearances.itemByName('ABS (blanc)')
    if not source:
        source = lib.appearances.item(0)
    if not source:
        raise RuntimeError('Apparence source introuvable')

    for body in root.meshBodies:
        name = body.name
        key = next((k for k in BASE_COLORS if k in name), None)
        if not key:
            continue
        r, g, b = BASE_COLORS[key]
        if 'Droite' in name:
            r, g, b = int(r * 0.72), int(g * 0.72), int(b * 0.72)
        appname = 'Cerveau_' + name
        appear = None
        try:
            appear = design.appearances.itemByName(appname)
        except Exception:
            pass
        if not appear:
            appear = design.appearances.addByCopy(source, appname)
        prop = None
        for p in appear.appearanceProperties:
            if p.name in ('Couleur', 'Color') and p.objectType == 'adsk::core::ColorProperty':
                prop = adsk.core.ColorProperty.cast(p)
                break
        if not prop:
            raise RuntimeError('Propriete Couleur introuvable sur ' + appname)
        prop.value = adsk.core.Color.create(r, g, b, 0)
        body.appearance = appear
        log('COULEUR ' + name + ' -> ' + appname)

    doc.save()
    log('COULEURS ET SAUVEGARDE OK')
except Exception:
    log(traceback.format_exc())
