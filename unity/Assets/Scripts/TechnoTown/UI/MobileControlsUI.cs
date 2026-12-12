using UnityEngine;
using UnityEngine.UI;
using UnityEngine.EventSystems;
using TechnoTown.Core;

namespace TechnoTown.UI
{
    // Simple on-screen controls for touch/mobile (also usable with mouse).
    public class MobileControlsUI : MonoBehaviour
    {
        private Font _font;

        private void Start()
        {
            _font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            Build();
        }

        private void Build()
        {
            var canvasGo = new GameObject("MobileControlsCanvas");
            var canvas = canvasGo.AddComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            canvas.sortingOrder = 5;
            var scaler = canvasGo.AddComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1600, 900);
            canvasGo.AddComponent<GraphicRaycaster>();

            // Only show on touch/small screens by default, but keep visible as helpful fallback.
            bool show = Application.isMobilePlatform || Screen.width <= 1400;
            canvasGo.SetActive(true);
            // If not mobile, make it subtle/smaller? keep visible for tablets/touch laptops.

            // D-pad
            var pad = Panel(canvasGo.transform, "Pad", new Color(0,0,0,0f), new Vector2(0,0), new Vector2(0,0), new Vector2(0,0), new Vector2(220,220), new Vector2(260,260));
            MakeHoldButton(pad.transform, "Up", "▲", new Vector2(130,190), new Vector2(90,80), v => SetMoveY(v ? 1 : 0));
            MakeHoldButton(pad.transform, "Down", "▼", new Vector2(130,60), new Vector2(90,80), v => SetMoveY(v ? -1 : 0));
            MakeHoldButton(pad.transform, "Left", "◀", new Vector2(55,125), new Vector2(90,80), v => SetMoveX(v ? -1 : 0));
            MakeHoldButton(pad.transform, "Right", "▶", new Vector2(205,125), new Vector2(90,80), v => SetMoveX(v ? 1 : 0));

            // Actions
            var actions = Panel(canvasGo.transform, "Actions", new Color(0,0,0,0f), new Vector2(1,0), new Vector2(1,0), new Vector2(1,0), new Vector2(-40,40), new Vector2(320,220));
            MakeTapButton(actions.transform, "Interact", "E\nInteragir", new Vector2(-80,130), new Vector2(140,100), () => MobileInput.InteractPressed = true);
            MakeHoldButton(actions.transform, "Jump", "Saut", new Vector2(-240,70), new Vector2(120,90), v => MobileInput.JumpHeld = v);

            // hide hint on desktop? keep; it's unobtrusive.
        }

        private int _mx; private int _my;
        private void SetMoveX(int v) { _mx = v; UpdateMove(); }
        private void SetMoveY(int v) { _my = v; UpdateMove(); }
        private void UpdateMove() { MobileInput.Move = new Vector2(_mx, _my); }

        private Image Panel(Transform parent, string name, Color color, Vector2 aMin, Vector2 aMax, Vector2 pivot, Vector2 pos, Vector2 size)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image));
            go.transform.SetParent(parent,false);
            var img = go.GetComponent<Image>(); img.color = color;
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin=aMin; rt.anchorMax=aMax; rt.pivot=pivot; rt.anchoredPosition=pos; rt.sizeDelta=size;
            return img;
        }

        private void MakeTapButton(Transform parent, string name, string label, Vector2 pos, Vector2 size, System.Action onTap)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image), typeof(Button));
            go.transform.SetParent(parent,false);
            go.GetComponent<Image>().color = new Color(0.15f,0.15f,0.15f,0.45f);
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin=new Vector2(1,0); rt.anchorMax=new Vector2(1,0); rt.pivot=new Vector2(0.5f,0.5f); rt.anchoredPosition=pos; rt.sizeDelta=size;
            var t = MakeText(go.transform, label, 20);
            var btn = go.GetComponent<Button>(); btn.onClick.AddListener(() => onTap());
        }

        private void MakeHoldButton(Transform parent, string name, string label, Vector2 pos, Vector2 size, System.Action<bool> onHold)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image));
            go.transform.SetParent(parent,false);
            go.GetComponent<Image>().color = new Color(0.15f,0.15f,0.15f,0.40f);
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin=new Vector2(0,0); rt.anchorMax=new Vector2(0,0); rt.pivot=new Vector2(0.5f,0.5f); rt.anchoredPosition=pos; rt.sizeDelta=size;
            MakeText(go.transform, label, 24);
            var trigger = go.AddComponent<EventTrigger>();
            AddTrigger(trigger, EventTriggerType.PointerDown, _ => onHold(true));
            AddTrigger(trigger, EventTriggerType.PointerUp, _ => onHold(false));
            AddTrigger(trigger, EventTriggerType.PointerExit, _ => onHold(false));
        }

        private void AddTrigger(EventTrigger trigger, EventTriggerType type, System.Action<BaseEventData> cb)
        {
            var entry = new EventTrigger.Entry { eventID = type };
            entry.callback.AddListener(new UnityEngine.Events.UnityAction<BaseEventData>(cb));
            trigger.triggers.Add(entry);
        }

        private Text MakeText(Transform parent, string label, int size)
        {
            var go = new GameObject("Label", typeof(RectTransform), typeof(Text));
            go.transform.SetParent(parent,false);
            var t = go.GetComponent<Text>(); t.font=_font; t.text=label; t.fontSize=size; t.alignment=TextAnchor.MiddleCenter; t.color=Color.white;
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin=Vector2.zero; rt.anchorMax=Vector2.one; rt.offsetMin=Vector2.zero; rt.offsetMax=Vector2.zero;
            return t;
        }
    }
}
