# -*- coding: utf-8 -*-
"""Script execute DANS Autodesk Fusion via le panneau Text Commands."""
import os
import traceback
import adsk.core
import adsk.fusion

LOG = r'C:\Users\hager\AppData\Local\Temp\opencode\fusion_build_log.txt'
STL_DIR = r'C:\Users\hager\AppData\Local\Temp\opencode\brain_stl'
F3D = r'\\DC2K22-PEDAGO\hager$\Documents\Projet par défaut\Cerveau_3D\Cerveau_didactique.f3d'

PARTS = [
    "01_Frontal_Gauche",
    "02_Parietal_Gauche",
    "03_Temporal_Gauche",
    "04_Occipital_Gauche",
    "01_Frontal_Droite",
    "02_Parietal_Droite",
    "03_Temporal_Droite",
    "04_Occipital_Droite",
    "09_Cervelet",
    "10_Tronc_cerebral",
]


def log(msg):
    with open(LOG, 'a', encoding='utf-8') as f:
        f.write(str(msg) + '\n')


def run(context):
    try:
        app = adsk.core.Application.get()
        log('=== debut ===')
        doc = app.documents.add(adsk.core.DocumentTypes.FusionDesignDocumentType)
        design = adsk.fusion.Design.cast(app.activeProduct)
        design.designType = adsk.fusion.DesignTypes.DirectDesignType
        root = design.rootComponent

        for name in PARTS:
            path = os.path.join(STL_DIR, name + '.stl')
            bodies = root.meshBodies.add(path, adsk.fusion.MeshUnits.MillimeterMeshUnit)
            if bodies and len(bodies) > 0:
                body = bodies[0]
                body.name = name
                log('OK  ' + name)
            else:
                log('ECHEC import ' + name)

        doc.saveAs(F3D)
        log('SAUVEGARDE OK : ' + F3D)
        log('=== fin ===')
    except Exception:
        log(traceback.format_exc())


run(None)
