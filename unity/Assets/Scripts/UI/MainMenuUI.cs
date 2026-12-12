using UnityEngine;

namespace VilleTechno.UI
{
    /// <summary>
    /// Menu principal MVP : choisir niveau (5e/4e/3e), lancer partie, options.
    /// </summary>
    public class MainMenuUI : MonoBehaviour
    {
        public void OnSelectLevel5e() => Debug.Log("Niveau choisi: 5e");
        public void OnSelectLevel4e() => Debug.Log("Niveau choisi: 4e");
        public void OnSelectLevel3e() => Debug.Log("Niveau choisi: 3e");

        public void OnPlayClicked()
        {
            // TODO: charger scène quartier
        }

        public void OnOptionsClicked()
        {
            // TODO: ouvrir panneau options graphiques
        }
    }
}
