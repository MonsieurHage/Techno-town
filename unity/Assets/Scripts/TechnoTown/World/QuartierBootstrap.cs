using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.EventSystems;
using TechnoTown.UI;

namespace TechnoTown.World
{
    // Builds the playable MVP quartier at runtime (works from an empty scene).
    public class QuartierBootstrap : MonoBehaviour
    {
        private void Awake()
        {
            if (FindObjectsByType<QuartierBootstrap>(FindObjectsSortMode.None).Length > 1) { Destroy(gameObject); return; }
            EnsureEventSystem();
            BuildLightingAndGround();
            var player = BuildPlayer();
            BuildCamera(player.transform);
            BuildHUD();
            BuildDistrict();
            BuildNPCsAndStations();
            BuildBoundaries();
            SpawnProps();
            DressWithKenney();
        }

        private void DressWithKenney()
        {
            var props = new GameObject("KenneyProps");
            props.transform.position = Vector3.zero;
            KenneyPropPlacer.TryDressQuartier(props.transform);
        }

        private void EnsureEventSystem()
        {
            if (FindFirstObjectByType<EventSystem>() != null) return;
            var es = new GameObject("EventSystem");
            es.AddComponent<EventSystem>();
#if ENABLE_INPUT_SYSTEM
            es.AddComponent<UnityEngine.InputSystem.UI.InputSystemUIInputModule>();
#else
            es.AddComponent<StandaloneInputModule>();
#endif
        }

        private Material MakeMat(Color color)
        {
            Shader shader = Shader.Find("Universal Render Pipeline/Lit");
            if (shader == null) shader = Shader.Find("Standard");
            if (shader == null) shader = Shader.Find("Unlit/Color");
            var mat = new Material(shader);
            if (mat.HasProperty("_BaseColor")) mat.SetColor("_BaseColor", color);
            if (mat.HasProperty("_Color")) mat.SetColor("_Color", color);
            mat.color = color;
            return mat;
        }

        private void BuildLightingAndGround()
        {
            var lightGo = new GameObject("Directional Light");
            var light = lightGo.AddComponent<Light>();
            light.type = LightType.Directional;
            light.color = new Color(1f, 0.96f, 0.88f);
            light.intensity = 1.2f;
            light.shadows = LightShadows.Soft;
            lightGo.transform.rotation = Quaternion.Euler(50f, -30f, 0f);

            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat;
            RenderSettings.ambientLight = new Color(0.55f, 0.65f, 0.75f);

            var ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
            ground.name = "Ground";
            ground.transform.position = new Vector3(0, 0, 0);
            ground.transform.localScale = new Vector3(12f, 1f, 12f);
            ground.GetComponent<Renderer>().material = MakeMat(new Color(0.35f, 0.55f, 0.28f));

            MakeRoad(new Vector3(0, 0.01f, 0), new Vector3(6f, 1f, 120f));
            MakeRoad(new Vector3(0, 0.01f, 10), new Vector3(120f, 1f, 5f));
            MakeRoad(new Vector3(0, 0.01f, -20), new Vector3(120f, 1f, 4f));
        }

        private void MakeRoad(Vector3 pos, Vector3 scale)
        {
            var road = GameObject.CreatePrimitive(PrimitiveType.Cube);
            road.name = "Road";
            road.transform.position = pos;
            road.transform.localScale = scale;
            road.GetComponent<Renderer>().material = MakeMat(new Color(0.25f, 0.25f, 0.27f));
        }

        private GameObject BuildPlayer()
        {
            var player = new GameObject("Player");
            player.tag = "Player";
            player.transform.position = new Vector3(0, 1f, -35f);

            var cc = player.AddComponent<CharacterController>();
            cc.height = 1.8f;
            cc.center = new Vector3(0, 0.9f, 0);
            cc.radius = 0.3f;

            var body = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            body.name = "Body";
            body.transform.SetParent(player.transform, false);
            body.transform.localPosition = new Vector3(0, 0.9f, 0);
            body.transform.localScale = new Vector3(0.6f, 0.9f, 0.6f);
            Object.Destroy(body.GetComponent<Collider>());
            body.GetComponent<Renderer>().material = MakeMat(new Color(0.15f, 0.45f, 0.75f));

            var head = GameObject.CreatePrimitive(PrimitiveType.Cube);
            head.name = "Visor";
            head.transform.SetParent(player.transform, false);
            head.transform.localPosition = new Vector3(0, 1.5f, 0.2f);
            head.transform.localScale = new Vector3(0.35f, 0.2f, 0.2f);
            Object.Destroy(head.GetComponent<Collider>());
            head.GetComponent<Renderer>().material = MakeMat(new Color(0.9f, 0.95f, 1f));

            var ctrl = player.AddComponent<SimplePlayerController>();
            ctrl.moveSpeed = 6f;
            return player;
        }

        private void BuildCamera(Transform target)
        {
            var existing = Camera.main;
            GameObject camGo;
            if (existing != null)
            {
                camGo = existing.gameObject;
                foreach (var al in camGo.GetComponents<AudioListener>()) Object.Destroy(al);
            }
            else
            {
                camGo = new GameObject("Main Camera");
                camGo.tag = "MainCamera";
                camGo.AddComponent<Camera>();
            }

            var cam = camGo.GetComponent<Camera>();
            if (cam == null) cam = camGo.AddComponent<Camera>();
            cam.clearFlags = CameraClearFlags.Skybox;
            cam.fieldOfView = 60f;
            if (camGo.GetComponent<AudioListener>() == null) camGo.AddComponent<AudioListener>();

            var orbit = camGo.GetComponent<SimpleOrbitCamera>();
            if (orbit == null) orbit = camGo.AddComponent<SimpleOrbitCamera>();
            orbit.target = target;
            camGo.transform.position = target.position + new Vector3(0, 4, -6);
            camGo.transform.LookAt(target.position + Vector3.up * 1.5f);

            var touch = camGo.GetComponent<TouchLook>();
            if (touch == null) touch = camGo.AddComponent<TouchLook>();
            touch.orbit = orbit;

            var player = target.GetComponent<SimplePlayerController>();
            if (player != null) player.cameraTransform = camGo.transform;
        }

        private void BuildHUD()
        {
            if (FindFirstObjectByType<HUDController>() == null)
            {
                var hud = new GameObject("HUD");
                hud.AddComponent<HUDController>();
            }
            if (FindFirstObjectByType<TechnoTown.UI.MobileControlsUI>() == null)
            {
                var mobile = new GameObject("MobileControls");
                mobile.AddComponent<TechnoTown.UI.MobileControlsUI>();
            }
        }

        private void BuildDistrict()
        {
            MakeBuilding("Mairie annexe", new Vector3(-18, 1.5f, 25), new Vector3(8, 3, 6), new Color(0.75f,0.72f,0.65f));
            MakeBuilding("Atelier techno", new Vector3(18, 1.5f, 25), new Vector3(8, 3, 6), new Color(0.7f,0.75f,0.8f));
            MakeBuilding("Immeuble A", new Vector3(-18, 2.5f, -5), new Vector3(6, 5, 6), new Color(0.8f,0.6f,0.55f));
            MakeBuilding("Immeuble B", new Vector3(18, 2.5f, -5), new Vector3(6, 5, 6), new Color(0.65f,0.75f,0.65f));
            MakeBuilding("Ecole", new Vector3(-20, 1.5f, -30), new Vector3(10, 3, 7), new Color(0.85f,0.8f,0.6f));
            MakeBuilding("Depot", new Vector3(20, 1.2f, -30), new Vector3(8, 2.4f, 7), new Color(0.6f,0.6f,0.62f));

            MakeSign("QUARTIER VILLE-BASSE", new Vector3(0, 2.5f, -40), new Color(0.1f,0.3f,0.5f));
            MakeSign("Carrefour", new Vector3(6, 2.2f, 10), new Color(0.4f,0.3f,0.1f));
            MakeSign("Point de collecte", new Vector3(-22, 2.2f, 10), new Color(0.2f,0.4f,0.2f));
        }

        private void MakeBuilding(string name, Vector3 pos, Vector3 scale, Color color)
        {
            var b = GameObject.CreatePrimitive(PrimitiveType.Cube);
            b.name = name;
            b.transform.position = pos;
            b.transform.localScale = scale;
            b.GetComponent<Renderer>().material = MakeMat(color);
        }

        private void MakeSign(string text, Vector3 pos, Color color)
        {
            var post = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            post.name = "SignPost_" + text;
            post.transform.position = new Vector3(pos.x, 1f, pos.z);
            post.transform.localScale = new Vector3(0.2f, 1f, 0.2f);
            post.GetComponent<Renderer>().material = MakeMat(new Color(0.3f,0.25f,0.2f));

            var board = GameObject.CreatePrimitive(PrimitiveType.Cube);
            board.name = "Sign_" + text;
            board.transform.position = pos;
            board.transform.localScale = new Vector3(3.5f, 0.8f, 0.1f);
            board.GetComponent<Renderer>().material = MakeMat(color);

            var tgo = new GameObject("Label");
            tgo.transform.SetParent(board.transform, false);
            tgo.transform.localPosition = new Vector3(0, 0, -0.6f);
            var tm = tgo.AddComponent<TextMesh>();
            tm.text = text;
            tm.fontSize = 32;
            tm.characterSize = 0.08f;
            tm.anchor = TextAnchor.MiddleCenter;
            tm.alignment = TextAlignment.Center;
            tm.color = Color.white;
        }

        private void BuildNPCsAndStations()
        {
            var lea = MakeNPC("Lea_Technicienne", new Vector3(10, 0, -15), new Color(1f,0.8f,0.2f));
            var leaNpc = lea.AddComponent<NpcInteractable>();
            leaNpc.npcName = "Léa (technicienne)";
            leaNpc.dialogueId = "npc_lea_intro";
            leaNpc.missionId = "m1_lampadaire";
            leaNpc.doneDialogueId = "npc_lea_done";
            MakeLabel(lea.transform, "Léa\n(technicienne)");

            var lamp = BuildLampadaire(new Vector3(6, 0, 8));
            var lampStation = lamp.AddComponent<MissionStation>();
            lampStation.missionId = "m1_lampadaire";
            var lampCol = lamp.GetComponent<BoxCollider>(); if (lampCol == null) lampCol = lamp.AddComponent<BoxCollider>();
            lampCol.isTrigger = true; lampCol.size = new Vector3(2f, 4f, 2f); lampCol.center = new Vector3(0,2f,0);

            var malik = MakeNPC("Malik_Adjoint", new Vector3(-12, 0, 18), new Color(0.2f,0.8f,0.6f));
            var malikNpc = malik.AddComponent<NpcInteractable>();
            malikNpc.npcName = "Malik (adjoint)";
            malikNpc.dialogueId = "npc_malik_intro";
            malikNpc.missionId = "m2_collecte";
            malikNpc.doneDialogueId = "npc_malik_done";
            MakeLabel(malik.transform, "Malik\n(adjoint)");

            var collecte = MakeCollectePoint(new Vector3(-20, 0, 10));
            var collecteStation = collecte.AddComponent<MissionStation>();
            collecteStation.missionId = "m2_collecte";
            var ccol = collecte.GetComponent<BoxCollider>(); if (ccol == null) ccol = collecte.AddComponent<BoxCollider>();
            ccol.isTrigger = true; ccol.size = new Vector3(4f, 2f, 3f); ccol.center = new Vector3(0,1f,0);

            var nora = MakeNPC("Nora_Riveraine", new Vector3(14, 0, 18), new Color(0.9f,0.45f,0.7f));
            var noraNpc = nora.AddComponent<NpcInteractable>();
            noraNpc.npcName = "Nora (riveraine)";
            noraNpc.dialogueId = "npc_nora_intro";
            noraNpc.missionId = "m3_carrefour";
            noraNpc.doneDialogueId = "npc_nora_done";
            MakeLabel(nora.transform, "Nora\n(riveraine)");

            var carrefour = MakeCarrefourPoint(new Vector3(6, 0, 14));
            var carrefourStation = carrefour.AddComponent<MissionStation>();
            carrefourStation.missionId = "m3_carrefour";
            var carCol = carrefour.GetComponent<BoxCollider>(); if (carCol == null) carCol = carrefour.AddComponent<BoxCollider>();
            carCol.isTrigger = true; carCol.size = new Vector3(4f, 2f, 3f); carCol.center = new Vector3(0,1f,0);
        }

        private GameObject MakeNPC(string name, Vector3 pos, Color color)
        {
            var npc = new GameObject(name);
            npc.transform.position = pos;
            var body = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            body.transform.SetParent(npc.transform, false);
            body.transform.localPosition = new Vector3(0, 0.9f, 0);
            body.transform.localScale = new Vector3(0.6f,0.9f,0.6f);
            Object.Destroy(body.GetComponent<Collider>());
            body.GetComponent<Renderer>().material = MakeMat(color);
            var head = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            head.transform.SetParent(npc.transform, false);
            head.transform.localPosition = new Vector3(0, 1.85f, 0);
            head.transform.localScale = Vector3.one * 0.45f;
            Object.Destroy(head.GetComponent<Collider>());
            head.GetComponent<Renderer>().material = MakeMat(color);

            var col = npc.AddComponent<BoxCollider>();
            col.isTrigger = true; col.size = new Vector3(2.2f, 2.5f, 2.2f); col.center = new Vector3(0,1.2f,0);
            return npc;
        }

        private void MakeLabel(Transform parent, string text)
        {
            var tgo = new GameObject("NameLabel");
            tgo.transform.SetParent(parent, false);
            tgo.transform.localPosition = new Vector3(0, 2.4f, 0);
            var tm = tgo.AddComponent<TextMesh>();
            tm.text = text; tm.fontSize = 28; tm.characterSize = 0.07f; tm.anchor = TextAnchor.MiddleCenter; tm.alignment = TextAlignment.Center; tm.color = Color.white;
            tgo.AddComponent<FaceCamera>();
        }

        private GameObject BuildLampadaire(Vector3 pos)
        {
            var root = new GameObject("Lampadaire_Mission1");
            root.transform.position = pos;
            var pole = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            pole.transform.SetParent(root.transform,false);
            pole.transform.localPosition = new Vector3(0,1.8f,0); pole.transform.localScale = new Vector3(0.2f,1.8f,0.2f);
            pole.GetComponent<Renderer>().material = MakeMat(new Color(0.3f,0.3f,0.32f));
            var arm = GameObject.CreatePrimitive(PrimitiveType.Cube);
            arm.transform.SetParent(root.transform,false); arm.transform.localPosition = new Vector3(0.5f,3.5f,0); arm.transform.localScale = new Vector3(1.2f,0.1f,0.1f);
            arm.GetComponent<Renderer>().material = MakeMat(new Color(0.3f,0.3f,0.32f));
            var lamp = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            lamp.name = "LampBulb";
            lamp.transform.SetParent(root.transform,false); lamp.transform.localPosition = new Vector3(1.0f,3.35f,0); lamp.transform.localScale = Vector3.one*0.35f;
            lamp.GetComponent<Renderer>().material = MakeMat(new Color(0.5f,0.5f,0.4f));

            var lightGo = new GameObject("LampLight");
            lightGo.transform.SetParent(root.transform,false); lightGo.transform.localPosition = new Vector3(1.0f,3.0f,0);
            var l = lightGo.AddComponent<Light>(); l.type = LightType.Point; l.range = 8f; l.intensity = 0f; l.color = new Color(1f,0.95f,0.7f);

            var flag = root.AddComponent<FlagActivatedObject>();
            flag.flag = "lampadaire_fixed"; flag.activeWhenFlagPresent = true;
            flag.targets = new GameObject[] { lightGo };

            var updater = root.AddComponent<LampVisual>();
            updater.bulb = lamp.GetComponent<Renderer>();
            updater.lightComp = l;

            MakeLabel(root.transform, "Lampadaire (mission 1)");
            return root;
        }

        private GameObject MakeCollectePoint(Vector3 pos)
        {
            var root = new GameObject("Collecte_Mission2");
            root.transform.position = pos;
            MakeBin(root.transform, new Vector3(-1.2f,0.4f,0), new Color(0.2f,0.6f,0.9f), "Bac bleu");
            MakeBin(root.transform, new Vector3(0f,0.4f,0), new Color(0.9f,0.85f,0.2f), "Bac jaune");
            MakeBin(root.transform, new Vector3(1.2f,0.4f,0), new Color(0.3f,0.75f,0.3f), "Bac vert");
            MakeLabel(root.transform, "Point de collecte (mission 2)");
            var sign = MakeSmallStatus(root.transform, "A AMELIORER", new Vector3(0,1.6f,0), new Color(0.8f,0.3f,0.2f));
            var ok = MakeSmallStatus(root.transform, "COLLECTE OK", new Vector3(0,1.6f,0), new Color(0.2f,0.7f,0.3f));
            ok.SetActive(false);
            var flag = root.AddComponent<FlagActivatedObject>(); flag.flag = "collecte_fixed"; flag.activeWhenFlagPresent = true; flag.targets = new GameObject[]{ ok };
            var flag2 = root.AddComponent<FlagActivatedObject>(); flag2.flag = "collecte_fixed"; flag2.activeWhenFlagPresent = false; flag2.targets = new GameObject[]{ sign };
            return root;
        }

        private void MakeBin(Transform parent, Vector3 localPos, Color color, string name)
        {
            var b = GameObject.CreatePrimitive(PrimitiveType.Cube); b.name = name; b.transform.SetParent(parent,false);
            b.transform.localPosition = localPos; b.transform.localScale = new Vector3(0.9f,0.8f,0.9f);
            b.GetComponent<Renderer>().material = MakeMat(color);
        }

        private GameObject MakeCarrefourPoint(Vector3 pos)
        {
            var root = new GameObject("Carrefour_Mission3");
            root.transform.position = pos;
            var pole = GameObject.CreatePrimitive(PrimitiveType.Cylinder); pole.transform.SetParent(root.transform,false);
            pole.transform.localPosition = new Vector3(0,1.5f,0); pole.transform.localScale = new Vector3(0.2f,1.5f,0.2f);
            pole.GetComponent<Renderer>().material = MakeMat(new Color(0.25f,0.25f,0.25f));
            var box = GameObject.CreatePrimitive(PrimitiveType.Cube); box.name="FeuBox"; box.transform.SetParent(root.transform,false);
            box.transform.localPosition = new Vector3(0,3.2f,0); box.transform.localScale = new Vector3(0.5f,1.1f,0.4f);
            box.GetComponent<Renderer>().material = MakeMat(new Color(0.1f,0.1f,0.1f));
            var red = GameObject.CreatePrimitive(PrimitiveType.Sphere); red.name="Red"; red.transform.SetParent(root.transform,false); red.transform.localPosition=new Vector3(0,3.55f,0.22f); red.transform.localScale=Vector3.one*0.22f;
            var green = GameObject.CreatePrimitive(PrimitiveType.Sphere); green.name="Green"; green.transform.SetParent(root.transform,false); green.transform.localPosition=new Vector3(0,2.95f,0.22f); green.transform.localScale=Vector3.one*0.22f;
            red.GetComponent<Renderer>().material = MakeMat(new Color(0.3f,0.1f,0.1f));
            green.GetComponent<Renderer>().material = MakeMat(new Color(0.1f,0.3f,0.1f));
            var updater = root.AddComponent<TrafficLightVisual>(); updater.red = red.GetComponent<Renderer>(); updater.green = green.GetComponent<Renderer>();
            MakeLabel(root.transform, "Carrefour (mission 3)");
            return root;
        }

        private GameObject MakeSmallStatus(Transform parent, string text, Vector3 localPos, Color color)
        {
            var tgo = new GameObject("Status_"+text); tgo.transform.SetParent(parent,false); tgo.transform.localPosition = localPos;
            var tm = tgo.AddComponent<TextMesh>(); tm.text=text; tm.fontSize=24; tm.characterSize=0.07f; tm.anchor=TextAnchor.MiddleCenter; tm.alignment=TextAlignment.Center; tm.color=color;
            tgo.AddComponent<FaceCamera>();
            return tgo;
        }

        private void BuildBoundaries()
        {
            MakeWall(new Vector3(0,1f, 60), new Vector3(120,2,1));
            MakeWall(new Vector3(0,1f,-60), new Vector3(120,2,1));
            MakeWall(new Vector3(60,1f,0), new Vector3(1,2,120));
            MakeWall(new Vector3(-60,1f,0), new Vector3(1,2,120));
        }
        private void MakeWall(Vector3 pos, Vector3 scale)
        {
            var w = GameObject.CreatePrimitive(PrimitiveType.Cube); w.name="Boundary"; w.transform.position=pos; w.transform.localScale=scale;
            w.GetComponent<Renderer>().material = MakeMat(new Color(0.5f,0.55f,0.5f,1f));
        }

        private void SpawnProps()
        {
            for (int i=0;i<10;i++) MakeTree(new Vector3(-30 + i*6,0,-45));
            for (int i=0;i<10;i++) MakeTree(new Vector3(-30 + i*6,0,45));
            for (int i=0;i<6;i++) MakeTree(new Vector3(-50,0,-25 + i*10));
            for (int i=0;i<6;i++) MakeTree(new Vector3(50,0,-25 + i*10));
        }
        private void MakeTree(Vector3 pos)
        {
            var root = new GameObject("Tree"); root.transform.position=pos;
            var trunk = GameObject.CreatePrimitive(PrimitiveType.Cylinder); trunk.transform.SetParent(root.transform,false); trunk.transform.localPosition=new Vector3(0,1f,0); trunk.transform.localScale=new Vector3(0.3f,1f,0.3f);
            trunk.GetComponent<Renderer>().material = MakeMat(new Color(0.45f,0.3f,0.15f));
            var crown = GameObject.CreatePrimitive(PrimitiveType.Sphere); crown.transform.SetParent(root.transform,false); crown.transform.localPosition=new Vector3(0,2.6f,0); crown.transform.localScale=Vector3.one*2.2f;
            crown.GetComponent<Renderer>().material = MakeMat(new Color(0.2f,0.55f,0.2f));
        }
    }

    public class FaceCamera : MonoBehaviour
    {
        private void LateUpdate()
        {
            var cam = Camera.main;
            if (cam == null) return;
            transform.rotation = Quaternion.LookRotation(transform.position - cam.transform.position);
        }
    }

    public class LampVisual : MonoBehaviour
    {
        public Renderer bulb; public Light lightComp;
        private void Update()
        {
            var gm = TechnoTown.Core.GameManager.Instance;
            bool on = gm != null && gm.HasFlag("lampadaire_fixed");
            if (lightComp != null) lightComp.intensity = on ? 2.2f : 0f;
            if (bulb != null)
            {
                var c = on ? new Color(1f,0.95f,0.5f) : new Color(0.4f,0.4f,0.35f);
                if (bulb.material.HasProperty("_BaseColor")) bulb.material.SetColor("_BaseColor", c);
                if (bulb.material.HasProperty("_Color")) bulb.material.SetColor("_Color", c);
                if (on) { bulb.material.EnableKeyword("_EMISSION"); bulb.material.SetColor("_EmissionColor", new Color(1f,0.9f,0.4f) * 1.5f); }
            }
        }
    }

    public class TrafficLightVisual : MonoBehaviour
    {
        public Renderer red; public Renderer green;
        private void Update()
        {
            var gm = TechnoTown.Core.GameManager.Instance;
            bool fixedIt = gm != null && gm.HasFlag("carrefour_fixed");
            SetColor(red, fixedIt ? new Color(0.2f,0.05f,0.05f) : new Color(1f,0.2f,0.2f));
            SetColor(green, fixedIt ? new Color(0.2f,1f,0.3f) : new Color(0.05f,0.2f,0.05f));
        }
        private void SetColor(Renderer r, Color c)
        {
            if (r == null) return;
            if (r.material.HasProperty("_BaseColor")) r.material.SetColor("_BaseColor", c);
            if (r.material.HasProperty("_Color")) r.material.SetColor("_Color", c);
        }
    }
}


