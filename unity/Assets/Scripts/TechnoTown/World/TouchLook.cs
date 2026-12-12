using UnityEngine;
using UnityEngine.EventSystems;
using TechnoTown.UI;

namespace TechnoTown.World
{
    // Makes touch drag rotate the orbit camera on the right side of the screen (mobile).
    public class TouchLook : MonoBehaviour
    {
        public SimpleOrbitCamera orbit;
        public float sensitivity = 0.15f;
        private int _fingerId = -1;
        private Vector2 _lastPos;

        private void Update()
        {
            if (orbit == null) orbit = FindFirstObjectByType<SimpleOrbitCamera>();
            if (orbit == null) return;
            if (Input.touchCount == 0) { _fingerId = -1; return; }

            for (int i = 0; i < Input.touchCount; i++)
            {
                var t = Input.GetTouch(i);
                if (t.phase == TouchPhase.Began)
                {
                    if (_fingerId == -1 && t.position.x > Screen.width * 0.45f && !IsPointerOverUI(t.fingerId))
                    {
                        _fingerId = t.fingerId; _lastPos = t.position;
                    }
                }
                else if (t.fingerId == _fingerId)
                {
                    if (t.phase == TouchPhase.Moved)
                    {
                        Vector2 delta = t.position - _lastPos;
                        _lastPos = t.position;
                        // apply by directly nudging camera transform yaw/pitch via orbit public fields not exposed;
                        // fallback: rotate target look using orbit's sensitivity by simulating mouse values is complex.
                        // Instead: send delta through orbit helper method.
                        orbit.ApplyLookDelta(delta * sensitivity);
                    }
                    else if (t.phase == TouchPhase.Ended || t.phase == TouchPhase.Canceled)
                    {
                        _fingerId = -1;
                    }
                }
            }
        }

        private bool IsPointerOverUI(int fingerId)
        {
            if (EventSystem.current == null) return false;
            return EventSystem.current.IsPointerOverGameObject(fingerId);
        }
    }
}
