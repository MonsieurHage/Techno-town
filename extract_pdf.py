import os
from pypdf import PdfReader
files = {
 "BO_SNT_2019_annexe.pdf": "BO_SNT_2019_annexe.txt",
 "Eduscol_apprendre_manipuler_image.pdf": "Eduscol_apprendre_manipuler_image.txt",
 "Eduscol_traitement_images.pdf": "Eduscol_traitement_images.txt",
 "Cahier_EduNum_SNT_NSI_n5_nov2026.pdf": "Cahier_EduNum_SNT_NSI_n5_nov2026.txt",
}
base = r"SNT_photographie_numerique\sources"
for pdf, txt in files.items():
    p = os.path.join(base, pdf)
    r = PdfReader(p)
    parts = []
    for page in r.pages:
        parts.append(page.extract_text() or "")
    text = "\n\n".join(parts)
    out = os.path.join(base, txt)
    with open(out, "w", encoding="utf-8") as f:
        f.write(text)
    print(pdf, "pages", len(r.pages), "chars", len(text))
