using UnityEngine;

namespace VilleTechno.Missions
{
    /// <summary>
    /// Gère l'état des missions MVP (chargement depuis JSON/ScriptableObject plus tard).
    /// </summary>
    public class MissionManager : MonoBehaviour
    {
        public string CurrentMissionId { get; private set; }

        public void StartMission(string missionId)
        {
            CurrentMissionId = missionId;
            Debug.Log($"[Mission] Démarrée: {missionId}");
            // TODO: instancier UI mission, objectifs, hooks adaptation
        }

        public void CompleteMission(bool success)
        {
            Debug.Log($"[Mission] Terminée ({success}): {CurrentMissionId}");
            // TODO: envoyer learning_events au backend
            CurrentMissionId = null;
        }
    }
}
