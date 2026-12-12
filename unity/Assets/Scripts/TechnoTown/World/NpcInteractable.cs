using UnityEngine;
using TechnoTown.Core;
using TechnoTown.RPG;

namespace TechnoTown.World
{
    public class NpcInteractable : MonoBehaviour
    {
        [Header("NPC")]
        public string npcName = "PNJ";
        public string dialogueId = "npc_default";
        public string missionId; // optional: used to swap to done dialogue
        public string doneDialogueId;
        [TextArea] public string prompt = "E : Parler";

        private bool _playerInRange;

        private void Reset()
        {
            var col = GetComponent<Collider>();
            if (col) col.isTrigger = true;
        }

        private void OnTriggerEnter(Collider other)
        {
            if (other.CompareTag("Player")) _playerInRange = true;
        }

        private void OnTriggerExit(Collider other)
        {
            if (other.CompareTag("Player")) _playerInRange = false;
        }

        private void Update()
        {
            if (!_playerInRange) return;
            bool interact = Input.GetKeyDown(KeyCode.E) || TechnoTown.Core.MobileInput.ConsumeInteract();
            if (interact)
            {
                var gm = GameManager.Instance;
                string id = dialogueId;
                if (gm != null && !string.IsNullOrEmpty(missionId) && gm.IsMissionCompleted(missionId) && !string.IsNullOrEmpty(doneDialogueId))
                    id = doneDialogueId;
                var ui = FindFirstObjectByType<TechnoTown.UI.HUDController>();
                if (ui != null) ui.OpenDialogue(DialogueDatabase.Get(id));
            }
        }

        private void OnGUI()
        {
            if (!_playerInRange) return;
            var style = new GUIStyle(GUI.skin.box) { fontSize = 16 };
            var size = style.CalcSize(new GUIContent(npcName + " — " + prompt));
            var rect = new Rect((Screen.width - size.x - 20) / 2, Screen.height - 100, size.x + 20, size.y + 12);
            GUI.Box(rect, npcName + " — " + prompt, style);
        }
    }
}


