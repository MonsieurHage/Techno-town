using UnityEngine;
using UnityEngine.SceneManagement;

namespace TechnoTown.Core
{
    public static class RuntimeSceneLoader
    {
        private static bool _initialized;

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        private static void Init()
        {
            if (_initialized) return;
            _initialized = true;
            SceneManager.sceneLoaded += OnSceneLoaded;
            OnSceneLoaded(SceneManager.GetActiveScene(), LoadSceneMode.Single);
        }

        private static void OnSceneLoaded(Scene scene, LoadSceneMode mode)
        {
            if (scene.name == "MainMenu")
            {
                if (Object.FindFirstObjectByType<TechnoTown.UI.MainMenuController>() != null) return;
                var go = new GameObject("MainMenu");
                go.AddComponent<TechnoTown.UI.MainMenuController>();
                EnsureCamera();
            }
            else if (scene.name == "Quartier_MVP" || scene.name == "Quartier" || scene.name == "City_Quartier_MVP")
            {
                if (Object.FindFirstObjectByType<TechnoTown.World.QuartierBootstrap>() != null) return;
                var go = new GameObject("QuartierBootstrap");
                go.AddComponent<TechnoTown.World.QuartierBootstrap>();
            }
        }

        private static void EnsureCamera()
        {
            if (Camera.main != null) return;
            var cam = new GameObject("Main Camera");
            cam.tag = "MainCamera";
            var c = cam.AddComponent<Camera>();
            c.clearFlags = CameraClearFlags.SolidColor;
            c.backgroundColor = new Color(0.1f, 0.16f, 0.22f);
            cam.AddComponent<AudioListener>();
            cam.transform.position = new Vector3(0, 1, -10);
        }
    }
}
