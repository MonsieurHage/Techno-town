using UnityEngine;

namespace VilleTechno.Core
{
    /// <summary>
    /// Point d'entrée MVP : initialisation, chargement settings, navigation vers menu/quartier.
    /// </summary>
    public class GameBootstrap : MonoBehaviour
    {
        [SerializeField] private string firstSceneName = "MainMenu";

        private void Start()
        {
            // TODO: charger options graphiques sauvegardées
            // TODO: vérifier auth/token si backend branché
            Debug.Log("VilleTechno bootstrap - MVP");
        }
    }
}
