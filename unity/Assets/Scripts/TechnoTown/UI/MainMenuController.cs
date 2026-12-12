using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using TechnoTown.Core;

namespace TechnoTown.UI
{
    // Builds a simple main menu at runtime if placed in an empty scene.
    public class MainMenuController : MonoBehaviour
    {
        private Font _font;
        private InputField _nameInput;
        private Dropdown _levelDropdown;
        private Text _status;

        private void Start()
        {
            _font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            Build();
        }

        private void Build()
        {
            EnsureEventSystem();
            var canvasGo = new GameObject("MenuCanvas");
            var canvas = canvasGo.AddComponent<Canvas>(); canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            var scaler = canvasGo.AddComponent<CanvasScaler>(); scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize; scaler.referenceResolution = new Vector2(1600,900);
            canvasGo.AddComponent<GraphicRaycaster>();

            var bg = Panel(canvasGo.transform, "BG", new Color(0.10f,0.16f,0.22f,1f), Vector2.zero, Vector2.one, Vector2.zero, Vector2.zero);
            bg.rectTransform.anchorMin=Vector2.zero; bg.rectTransform.anchorMax=Vector2.one; bg.rectTransform.offsetMin=Vector2.zero; bg.rectTransform.offsetMax=Vector2.zero;

            var card = Panel(canvasGo.transform, "Card", new Color(0.96f,0.96f,0.94f,0.98f), new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(900,700));
            Txt(card.transform, "Title", "VILLE TECHNO", 52, TextAnchor.MiddleCenter, new Color(0.1f,0.25f,0.35f), new Vector2(0,270), new Vector2(800,70));
            Txt(card.transform, "Sub", "Ingénieur·e de la ville — Cycle 4 (Technologie)", 24, TextAnchor.MiddleCenter, new Color(0.25f,0.35f,0.4f), new Vector2(0,220), new Vector2(800,40));
            Txt(card.transform, "Pitch", "Explore le quartier, parle aux habitants, résous des missions techniques\net fais évoluer la ville. (MVP : 1 quartier, 3 missions, niveau 5e)", 20, TextAnchor.MiddleCenter, new Color(0.2f,0.2f,0.2f), new Vector2(0,150), new Vector2(800,70));

            Txt(card.transform, "NameLbl", "Ton nom :", 20, TextAnchor.MiddleLeft, Color.black, new Vector2(-200,80), new Vector2(300,30));
            _nameInput = Input(card.transform, "NameInput", "Ingénieur·e", new Vector2(80,80), new Vector2(420,44));

            Txt(card.transform, "LvlLbl", "Niveau d'entrée :", 20, TextAnchor.MiddleLeft, Color.black, new Vector2(-200,20), new Vector2(300,30));
            _levelDropdown = DropdownField(card.transform, "Level", new Vector2(80,20), new Vector2(420,44));

            Btn(card.transform, "Play", "Commencer / Continuer", new Vector2(0,-70), new Vector2(420,56), new Color(0.2f,0.55f,0.3f,1f), OnPlay);
            Btn(card.transform, "New", "Nouvelle partie", new Vector2(0,-140), new Vector2(420,48), new Color(0.2f,0.45f,0.7f,1f), OnNew);
            Btn(card.transform, "Reset", "Effacer la sauvegarde", new Vector2(0,-200), new Vector2(420,42), new Color(0.7f,0.3f,0.25f,1f), OnReset);
            Btn(card.transform, "Quit", "Quitter", new Vector2(0,-260), new Vector2(420,42), new Color(0.4f,0.4f,0.4f,1f), () => Application.Quit());

            _status = Txt(card.transform, "Status", "", 18, TextAnchor.MiddleCenter, new Color(0.1f,0.4f,0.15f), new Vector2(0,-320), new Vector2(800,30));

            var gm = GameManager.Instance;
            if (gm != null)
            {
                _nameInput.text = gm.Save.profile.displayName;
                _levelDropdown.value = gm.Save.profile.chosenLevel == SchoolLevel.Cinquieme ? 0 : gm.Save.profile.chosenLevel == SchoolLevel.Quatrieme ? 1 : 2;
                _status.text = "Sauvegarde détectée : " + gm.Save.profile.displayName + " (" + gm.Save.profile.chosenLevel + ") — " + gm.CompletedMissionCount() + "/3 missions.";
            }
        }

        private void OnPlay()
        {
            var gm = GameManager.Instance; if (gm == null) { SceneManager.LoadScene("Quartier_MVP"); return; }
            // if profile not set, set it
            if (string.IsNullOrEmpty(gm.Save.profile.displayName)) gm.Save.profile.displayName = _nameInput.text;
            gm.SaveNow();
            SceneManager.LoadScene("Quartier_MVP");
        }

        private void OnNew()
        {
            var gm = GameManager.Instance; if (gm == null) return;
            var level = _levelDropdown.value == 0 ? SchoolLevel.Cinquieme : _levelDropdown.value == 1 ? SchoolLevel.Quatrieme : SchoolLevel.Troisieme;
            gm.NewGame(_nameInput.text, level);
            _status.text = "Nouvelle partie créée. Bonne mission, " + gm.Save.profile.displayName + " !";
            SceneManager.LoadScene("Quartier_MVP");
        }

        private void OnReset()
        {
            var gm = GameManager.Instance; if (gm == null) return;
            gm.ResetSave();
            _status.text = "Sauvegarde effacée.";
        }
        private void EnsureEventSystem()
        {
            if (FindFirstObjectByType<UnityEngine.EventSystems.EventSystem>() != null) return;
            var es = new GameObject("EventSystem");
            es.AddComponent<UnityEngine.EventSystems.EventSystem>();
#if ENABLE_INPUT_SYSTEM
            es.AddComponent<UnityEngine.InputSystem.UI.InputSystemUIInputModule>();
#else
            es.AddComponent<UnityEngine.EventSystems.StandaloneInputModule>();
#endif
        }


        private Image Panel(Transform parent, string name, Color color, Vector2 aMin, Vector2 aMax, Vector2 pivot, Vector2 size)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image));
            go.transform.SetParent(parent,false);
            var img = go.GetComponent<Image>(); img.color = color;
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin=aMin; rt.anchorMax=aMax; rt.pivot=pivot; rt.sizeDelta=size; rt.anchoredPosition=Vector2.zero;
            return img;
        }
        private Text Txt(Transform parent, string name, string content, int size, TextAnchor anchor, Color color, Vector2 pos, Vector2 dim)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Text));
            go.transform.SetParent(parent,false);
            var t = go.GetComponent<Text>(); t.font=_font; t.text=content; t.fontSize=size; t.alignment=anchor; t.color=color;
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin=new Vector2(0.5f,0.5f); rt.anchorMax=new Vector2(0.5f,0.5f); rt.anchoredPosition=pos; rt.sizeDelta=dim;
            return t;
        }
        private Button Btn(Transform parent, string name, string label, Vector2 pos, Vector2 size, Color color, UnityEngine.Events.UnityAction onClick)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image), typeof(Button));
            go.transform.SetParent(parent,false);
            go.GetComponent<Image>().color=color;
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin=new Vector2(0.5f,0.5f); rt.anchorMax=new Vector2(0.5f,0.5f); rt.anchoredPosition=pos; rt.sizeDelta=size;
            var t = Txt(go.transform, "L", label, 22, TextAnchor.MiddleCenter, Color.white, Vector2.zero, size);
            t.rectTransform.anchorMin=Vector2.zero; t.rectTransform.anchorMax=Vector2.one; t.rectTransform.offsetMin=Vector2.zero; t.rectTransform.offsetMax=Vector2.zero;
            var b = go.GetComponent<Button>(); b.onClick.AddListener(onClick); return b;
        }
        private InputField Input(Transform parent, string name, string placeholder, Vector2 pos, Vector2 size)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image), typeof(InputField));
            go.transform.SetParent(parent,false);
            go.GetComponent<Image>().color = Color.white;
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin=new Vector2(0.5f,0.5f); rt.anchorMax=new Vector2(0.5f,0.5f); rt.anchoredPosition=pos; rt.sizeDelta=size;
            var text = Txt(go.transform, "Text", "", 20, TextAnchor.MiddleLeft, Color.black, Vector2.zero, size- new Vector2(20,0));
            text.rectTransform.anchorMin=Vector2.zero; text.rectTransform.anchorMax=Vector2.one; text.rectTransform.offsetMin=new Vector2(10,6); text.rectTransform.offsetMax=new Vector2(-10,-6);
            var ph = Txt(go.transform, "Placeholder", placeholder, 20, TextAnchor.MiddleLeft, new Color(0.5f,0.5f,0.5f), Vector2.zero, size);
            ph.rectTransform.anchorMin=Vector2.zero; ph.rectTransform.anchorMax=Vector2.one; ph.rectTransform.offsetMin=new Vector2(10,6); ph.rectTransform.offsetMax=new Vector2(-10,-6);
            var input = go.GetComponent<InputField>(); input.textComponent = text; input.placeholder = ph; input.text = placeholder;
            return input;
        }
        private Dropdown DropdownField(Transform parent, string name, Vector2 pos, Vector2 size)
        {
            // Minimal dropdown: use 3 buttons instead for reliability in runtime-built UI
            // We'll fake with a simple cycling button setup via a real Dropdown is complex to build fully.
            var go = new GameObject(name, typeof(RectTransform), typeof(Image), typeof(Dropdown));
            go.transform.SetParent(parent,false);
            go.GetComponent<Image>().color = Color.white;
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin=new Vector2(0.5f,0.5f); rt.anchorMax=new Vector2(0.5f,0.5f); rt.anchoredPosition=pos; rt.sizeDelta=size;
            var label = Txt(go.transform, "Label", "5e", 20, TextAnchor.MiddleLeft, Color.black, Vector2.zero, size);
            label.rectTransform.anchorMin=Vector2.zero; label.rectTransform.anchorMax=Vector2.one; label.rectTransform.offsetMin=new Vector2(10,6); label.rectTransform.offsetMax=new Vector2(-30,-6);
            // template (required)
            var template = new GameObject("Template", typeof(RectTransform), typeof(Image), typeof(ScrollRect));
            template.transform.SetParent(go.transform,false);
            template.SetActive(false);
            var trt = template.GetComponent<RectTransform>(); trt.anchorMin=new Vector2(0,0); trt.anchorMax=new Vector2(1,0); trt.pivot=new Vector2(0.5f,1); trt.anchoredPosition=new Vector2(0,2); trt.sizeDelta=new Vector2(0,150);
            template.GetComponent<Image>().color=Color.white;
            var viewport = new GameObject("Viewport", typeof(RectTransform), typeof(Mask), typeof(Image));
            viewport.transform.SetParent(template.transform,false);
            var vrt = viewport.GetComponent<RectTransform>(); vrt.anchorMin=Vector2.zero; vrt.anchorMax=Vector2.one; vrt.offsetMin=Vector2.zero; vrt.offsetMax=Vector2.zero;
            viewport.GetComponent<Image>().color=Color.white; viewport.GetComponent<Mask>().showMaskGraphic=false;
            var content = new GameObject("Content", typeof(RectTransform));
            content.transform.SetParent(viewport.transform,false);
            var crt = content.GetComponent<RectTransform>(); crt.anchorMin=new Vector2(0,1); crt.anchorMax=new Vector2(1,1); crt.pivot=new Vector2(0.5f,1); crt.anchoredPosition=Vector2.zero; crt.sizeDelta=new Vector2(0,28);
            var item = new GameObject("Item", typeof(RectTransform), typeof(Toggle));
            item.transform.SetParent(content.transform,false);
            var irt = item.GetComponent<RectTransform>(); irt.anchorMin=new Vector2(0,0.5f); irt.anchorMax=new Vector2(1,0.5f); irt.sizeDelta=new Vector2(0,28);
            var itemLabel = Txt(item.transform, "Item Label", "", 18, TextAnchor.MiddleLeft, Color.black, Vector2.zero, new Vector2(0,28));
            itemLabel.rectTransform.anchorMin=Vector2.zero; itemLabel.rectTransform.anchorMax=Vector2.one; itemLabel.rectTransform.offsetMin=new Vector2(10,2); itemLabel.rectTransform.offsetMax=new Vector2(-10,-2);
            var toggle = item.GetComponent<Toggle>();
            var itemBg = item.AddComponent<Image>(); itemBg.color=new Color(0.9f,0.95f,1f,1f);
            toggle.targetGraphic = itemBg;
            var sr = template.GetComponent<ScrollRect>(); sr.content=crt; sr.viewport=vrt;
            var dd = go.GetComponent<Dropdown>(); dd.targetGraphic = go.GetComponent<Image>(); dd.template = trt; dd.captionText = label; dd.itemText = itemLabel;
            dd.options.Clear();
            dd.options.Add(new Dropdown.OptionData("5e (entrée recommandée)"));
            dd.options.Add(new Dropdown.OptionData("4e"));
            dd.options.Add(new Dropdown.OptionData("3e"));
            dd.value = 0; dd.RefreshShownValue();
            return dd;
        }
    }
}



