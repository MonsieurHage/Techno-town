using System.Collections.Generic;
using UnityEngine;

namespace TechnoTown.World
{
    // Spawns Kenney GLB models (Unity imports .glb) as city dressing when available.
    // Falls back silently if assets are missing, keeping the primitive MVP playable.
    public static class KenneyPropPlacer
    {
        private static readonly Dictionary<string, GameObject> Cache = new Dictionary<string, GameObject>();

        public static GameObject Place(string assetPath, Vector3 position, float yRotation = 0f, float uniformScale = 1f, Transform parent = null)
        {
            var prefab = Load(assetPath);
            if (prefab == null) return null;
            var go = Object.Instantiate(prefab, position, Quaternion.Euler(0, yRotation, 0), parent);
            go.name = prefab.name;
            go.transform.localScale = Vector3.one * uniformScale;
            return go;
        }

        public static GameObject Load(string assetPath)
        {
            if (string.IsNullOrEmpty(assetPath)) return null;
            if (Cache.TryGetValue(assetPath, out var cached)) return cached;
#if UNITY_EDITOR
            var go = UnityEditor.AssetDatabase.LoadAssetAtPath<GameObject>(assetPath);
            Cache[assetPath] = go;
            return go;
#else
            Cache[assetPath] = null;
            return null;
#endif
        }

        public static void TryDressQuartier(Transform parent)
        {
#if UNITY_EDITOR
            string roads = "Assets/External/Kenney/city-kit-roads/Models/GLB format/";
            string suburb = "Assets/External/Kenney/city-kit-suburban/Models/GLB format/";
            string commercial = "Assets/External/Kenney/city-kit-commercial/Models/GLB format/";

            // main north-south road
            for (int i = -4; i <= 4; i++)
                Place(roads + "road-straight.glb", new Vector3(0, 0.01f, i * 10), 0f, 4f, parent);
            // east-west roads
            for (int i = -4; i <= 4; i++)
            {
                Place(roads + "road-straight.glb", new Vector3(i * 10, 0.01f, 10), 90f, 4f, parent);
                Place(roads + "road-straight.glb", new Vector3(i * 10, 0.01f, -20), 90f, 4f, parent);
            }
            Place(roads + "road-crossroad.glb", new Vector3(0, 0.01f, 10), 0f, 4f, parent);
            Place(roads + "road-crossroad.glb", new Vector3(0, 0.01f, -20), 0f, 4f, parent);

            // suburban buildings
            Place(suburb + "building-type-a.glb", new Vector3(-18, 0, 28), 90f, 3.5f, parent);
            Place(suburb + "building-type-b.glb", new Vector3(18, 0, 28), -90f, 3.5f, parent);
            Place(suburb + "building-type-c.glb", new Vector3(-18, 0, -5), 90f, 3.5f, parent);
            Place(suburb + "building-type-d.glb", new Vector3(18, 0, -5), -90f, 3.5f, parent);
            Place(suburb + "building-type-e.glb", new Vector3(-20, 0, -32), 90f, 3.5f, parent);
            Place(suburb + "building-type-f.glb", new Vector3(20, 0, -32), -90f, 3.5f, parent);
            Place(suburb + "building-type-g.glb", new Vector3(-35, 0, -5), 90f, 3.5f, parent);
            Place(suburb + "building-type-h.glb", new Vector3(35, 0, -5), -90f, 3.5f, parent);

            // commercial
            Place(commercial + "building-a.glb", new Vector3(-35, 0, 28), 90f, 3.0f, parent);
            Place(commercial + "building-b.glb", new Vector3(35, 0, 28), -90f, 3.0f, parent);
            Place(commercial + "building-c.glb", new Vector3(35, 0, -32), -90f, 3.0f, parent);

            // driveways/details
            Place(suburb + "driveway-long.glb", new Vector3(-10, 0.01f, 28), 90f, 3.5f, parent);
            Place(suburb + "driveway-long.glb", new Vector3(10, 0.01f, 28), -90f, 3.5f, parent);
            Place(suburb + "fence.glb", new Vector3(-25, 0, 18), 0f, 3f, parent);
            Place(suburb + "fence.glb", new Vector3(25, 0, 18), 0f, 3f, parent);

            // street props
            Place(roads + "light-curved.glb", new Vector3(5, 0, 0), 180f, 4f, parent);
            Place(roads + "light-curved.glb", new Vector3(-5, 0, 20), 0f, 4f, parent);
            Place(roads + "light-curved.glb", new Vector3(5, 0, -20), 180f, 4f, parent);
            Place(roads + "light-curved.glb", new Vector3(-5, 0, -30), 0f, 4f, parent);
            Place(roads + "light-square.glb", new Vector3(3.5f, 0, 13.5f), 180f, 4f, parent);
            Place(roads + "light-square.glb", new Vector3(-3.5f, 0, 6.5f), 0f, 4f, parent);

            // trees (suburban kit)
            Place(suburb + "tree-small.glb", new Vector3(-30, 0, -45), 0f, 3.5f, parent);
            Place(suburb + "tree-small.glb", new Vector3(-18, 0, -45), 20f, 3.2f, parent);
            Place(suburb + "tree-large.glb", new Vector3(30, 0, -45), 0f, 3.5f, parent);
            Place(suburb + "tree-large.glb", new Vector3(42, 0, -45), 40f, 3.2f, parent);
            Place(suburb + "tree-small.glb", new Vector3(-42, 0, 40), 0f, 3.5f, parent);
            Place(suburb + "tree-large.glb", new Vector3(42, 0, 40), 10f, 3.5f, parent);
#endif
        }
    }
}
