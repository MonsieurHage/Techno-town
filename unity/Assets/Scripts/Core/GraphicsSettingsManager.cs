using UnityEngine;

namespace VilleTechno.Core
{
    /// <summary>
    /// Gère les presets graphiques (Bas/Moyen/Haut) et renduscale/ombres/post-process.
    /// À lier au menu Options et persisté (PlayerPrefs au minimum pour WebGL).
    /// </summary>
    public class GraphicsSettingsManager : MonoBehaviour
    {
        public enum GraphicsPreset { Low, Medium, High }

        [SerializeField] private GraphicsPreset currentPreset = GraphicsPreset.Medium;

        public void ApplyPreset(GraphicsPreset preset)
        {
            currentPreset = preset;
            // TODO: appliquer QualitySettings, render scale (URP) ou équivalent, ombres, etc.
            Debug.Log($"[Graphics] Preset appliqué: {preset}");
        }
    }
}
