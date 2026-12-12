using UnityEngine;
using TechnoTown.Core;
using TechnoTown.Missions;

namespace TechnoTown.World
{
    public class MissionStation : MonoBehaviour
    {
        public string missionId;
        [TextArea] public string prompt = "E : Examiner";
        private bool _playerInRange;

        private void Reset()
        {
            var col = GetComponent<Collider>();
            if (col) col.isTrigger = true;
        }

        private void OnTriggerEnter(Collider other) { if (other.CompareTag("Player")) _playerInRange = true; }
        private void OnTriggerExit(Collider other) { if (other.CompareTag("Player")) _playerInRange = false; }

        private void Update()
        {
            bool interact = Input.GetKeyDown(KeyCode.E) || TechnoTown.Core.MobileInput.ConsumeInteract();
            if (!_playerInRange || !interact) return;
            var gm = GameManager.Instance;
            if (gm == null) return;
            var def = MissionDatabase.Get(missionId);
            if (def == null) { gm.Toast("Mission inconnue."); return; }
            var ui = FindFirstObjectByType<TechnoTown.UI.HUDController>();
            if (ui == null) return;

            if (!gm.IsMissionCompleted(missionId) && gm.GetOrCreateMissionProgress(missionId).status == "not_started")
            {
                ui.ShowNotice("Parle d'abord à " + def.npcName + " pour accepter la mission.");
                return;
            }
            ui.OpenMissionPanel(def);
        }

        private void OnGUI()
        {
            if (!_playerInRange) return;
            var def = MissionDatabase.Get(missionId);
            string label = (def != null ? def.title : "Station") + " — " + prompt;
            var style = new GUIStyle(GUI.skin.box) { fontSize = 16 };
            var size = style.CalcSize(new GUIContent(label));
            var rect = new Rect((Screen.width - size.x - 20) / 2, Screen.height - 130, size.x + 20, size.y + 12);
            GUI.Box(rect, label, style);
        }
    }
}


