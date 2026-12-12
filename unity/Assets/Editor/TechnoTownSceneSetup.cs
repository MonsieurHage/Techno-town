using UnityEngine;
using UnityEngine.SceneManagement;
#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
#endif

namespace TechnoTown.Editor
{
#if UNITY_EDITOR
    public static class TechnoTownSceneSetup
    {
        [MenuItem("TechnoTown/Setup MVP Scenes")]
        public static void SetupScenes()
        {
            EnsureFolders();
            CreateMainMenuScene("Assets/Scenes/MainMenu.unity");
            CreateQuartierScene("Assets/Scenes/Quartier_MVP.unity");
            UpdateBuildSettings();
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();
            Debug.Log("TechnoTown: scènes MVP créées (MainMenu, Quartier_MVP) et ajoutées au Build Settings.");
        }

        [MenuItem("TechnoTown/Build WebGL (local)")]
        public static void BuildWebGL()
        {
            SetupScenes();
            var scenes = new[] { "Assets/Scenes/MainMenu.unity", "Assets/Scenes/Quartier_MVP.unity" };
            var opts = new BuildPlayerOptions
            {
                scenes = scenes,
                locationPathName = "Builds/WebGL",
                target = BuildTarget.WebGL,
                options = BuildOptions.None
            };
            var report = BuildPipeline.BuildPlayer(opts);
            Debug.Log("TechnoTown build: " + report.summary.result);
        }

        private static void EnsureFolders()
        {
            if (!AssetDatabase.IsValidFolder("Assets/Scenes")) AssetDatabase.CreateFolder("Assets", "Scenes");
        }

        private static void CreateMainMenuScene(string path)
        {
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var go = new GameObject("MainMenu");
            go.AddComponent<TechnoTown.UI.MainMenuController>();
            var cam = new GameObject("Camera"); cam.AddComponent<Camera>(); cam.tag = "MainCamera"; cam.transform.position = new Vector3(0,1,-10);
            EditorSceneManager.SaveScene(scene, path);
        }

        private static void CreateQuartierScene(string path)
        {
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var boot = new GameObject("QuartierBootstrap");
            boot.AddComponent<TechnoTown.World.QuartierBootstrap>();
            EditorSceneManager.SaveScene(scene, path);
        }

        private static void UpdateBuildSettings()
        {
            var scenes = new[]
            {
                new EditorBuildSettingsScene("Assets/Scenes/MainMenu.unity", true),
                new EditorBuildSettingsScene("Assets/Scenes/Quartier_MVP.unity", true),
            };
            EditorBuildSettings.scenes = scenes;
        }
    }
#endif
}
