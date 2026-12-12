# -*- coding: utf-8 -*-
"""Cree un NOUVEAU document Fusion avec les 10 coquilles creuses."""
import os
import traceback
import adsk.core
import adsk.fusion

LOG = r'C:\Users\hager\AppData\Local\Temp\opencode\fusion_hollow_log.txt'
STL_DIR = r'C:\Users\hager\AppData\Local\Temp\opencode\brain_stl_hollow'

PARTS = [
    "01_Frontal_Gauche", "02_Parietal_Gauche", "03_Temporal_Gauche",
    "04_Occipital_Gauche", "01_Frontal_Droite", "02_Parietal_Droite",
    "03_Temporal_Droite", "04_Occipital_Droite", "09_Cervelet",
    "10_Tronc_cerebral",
]
COLORS = {
    'Frontal': (70, 130, 220), 'Parietal': (70, 185, 120),
    'Temporal': (235, 155, 60), 'Occipital': (155, 105, 205),
    'Cervelet': (210, 80, 80), 'Tronc': (150, 155, 165),
}


def log(msg):
    with open(LOG, 'a', encoding='utf-8') as f:
        f.write(str(msg) + '\n')


try:
    app = adsk.core.Application.get()
    log('=== nouveau cerveau creux ===')

    doc = app.documents.add(adsk.core.DocumentTypes.FusionDesignDocumentType)
    design = adsk.fusion.Design.cast(app.activeProduct)
    design.designType = adsk.fusion.DesignTypes.DirectDesignType
    root = design.rootComponent

    for name in PARTS:
        path = os.path.join(STL_DIR, name + '.stl')
        bodies = root.meshBodies.add(path, adsk.fusion.MeshUnits.MillimeterMeshUnit)
        body = bodies[0]
        body.name = name + '_Creux'
        log('OK  ' + body.name)

    # Apparences
    lib = app.materialLibraries.item(0)
    source = lib.appearances.itemByName('ABS (blanc)') or lib.appearances.item(0)
    for body in root.meshBodies:
        key = next((k for k in COLORS if k in body.name), None)
        if not key:
            continue
        r, g, b = COLORS[key]
        if 'Droite' in body.name:
            r, g, b = int(r * 0.72), int(g * 0.72), int(b * 0.72)
        appname = 'CerveauCreux_' + body.name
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
        if prop:
            prop.value = adsk.core.Color.create(r, g, b, 0)
        body.appearance = appear
    log('couleurs appliquees')

    # Sauvegarde cloud
    projects = app.data.dataProjects
    folder = None
    for i in range(projects.count):
        prj = projects.item(i)
        if prj.name == 'Default Project':
            folder = prj.rootFolder
            break
        if folder is None:
            folder = prj.rootFolder
    if folder is None:
        raise RuntimeError('Aucun projet Fusion disponible')
    ok = doc.saveAs('Cerveau_didactique_Creux', folder,
                    'Cerveau creux - 10 coquilles a remplissage partiel', 'cerveau_creux')
    log('saveAs cloud : ' + str(ok))
    ok2 = doc.save('Cerveau creux - 10 coquilles - remplissage partiel')
    log('save final : ' + str(ok2))
    log('corps : ' + str(root.meshBodies.count))
    log('document : ' + doc.name)
    log('=== fin OK ===')
except Exception:
    log(traceback.format_exc())
