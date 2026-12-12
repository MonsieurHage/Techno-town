using UnityEngine;
using TechnoTown.Core;

namespace TechnoTown.World
{
    // Simple visual toggles based on mission flags
    public class FlagActivatedObject : MonoBehaviour
    {
        public string flag;
        public bool activeWhenFlagPresent = true;
        public GameObject[] targets;

        private void Start() { Refresh(); }

        private void Update() { Refresh(); }

        private void Refresh()
        {
            var gm = GameManager.Instance;
            bool has = gm != null && gm.HasFlag(flag);
            bool active = has ? activeWhenFlagPresent : !activeWhenFlagPresent;
            foreach (var t in targets) if (t != null && t.activeSelf != active) t.SetActive(active);
        }
    }
}

