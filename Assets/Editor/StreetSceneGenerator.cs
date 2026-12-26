#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

namespace AliAsan.StreetWalker.Editor
{
    public static class StreetSceneGenerator
    {
        private const string SceneFolder = "Assets/Scenes";
        private const string ScenePath = SceneFolder + "/Main.unity";

        [MenuItem("Tools/AliAsan/Generate Street Scene")]
        public static void Generate()
        {
            if (!AssetDatabase.IsValidFolder(SceneFolder))
                AssetDatabase.CreateFolder("Assets", "Scenes");

            Scene scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);

            Material road = MakeMaterial("Road", new Color(0.17f, 0.18f, 0.20f));
            Material pavement = MakeMaterial("Pavement", new Color(0.48f, 0.49f, 0.47f));
            Material buildingA = MakeMaterial("BuildingWarm", new Color(0.63f, 0.55f, 0.46f));
            Material buildingB = MakeMaterial("BuildingCool", new Color(0.43f, 0.51f, 0.57f));
            Material glass = MakeMaterial("WindowGlass", new Color(0.19f, 0.34f, 0.43f));
            Material white = MakeMaterial("RoadMarking", new Color(0.88f, 0.87f, 0.78f));
            Material green = MakeMaterial("TreeGreen", new Color(0.12f, 0.35f, 0.17f));
            Material trunk = MakeMaterial("TreeTrunk", new Color(0.28f, 0.17f, 0.10f));
            Material dark = MakeMaterial("LampDark", new Color(0.12f, 0.13f, 0.14f));

            Cube("Road", new Vector3(0, -0.12f, 0), new Vector3(9f, 0.24f, 110f), road);
            Cube("LeftSidewalk", new Vector3(-5.4f, -0.02f, 0), new Vector3(1.8f, 0.35f, 110f), pavement);
            Cube("RightSidewalk", new Vector3(5.4f, -0.02f, 0), new Vector3(1.8f, 0.35f, 110f), pavement);
            Cube("LeftKerb", new Vector3(-4.45f, 0.12f, 0), new Vector3(0.12f, 0.25f, 110f), white);
            Cube("RightKerb", new Vector3(4.45f, 0.12f, 0), new Vector3(0.12f, 0.25f, 110f), white);
            for (int z = -48; z <= 48; z += 8)
                Cube("RoadDash", new Vector3(0, 0.012f, z), new Vector3(0.12f, 0.025f, 3.2f), white);

            for (int z = -42; z <= 42; z += 14)
            {
                CreateBuilding(-8.2f, z, buildingA, glass, z);
                CreateBuilding(8.2f, z + 6f, buildingB, glass, z + 6);
                CreateLamp(-4.8f, z - 5f, dark);
                CreateLamp(4.8f, z + 2f, dark);
                CreateTree(-5.8f, z + 3f, trunk, green);
                CreateTree(5.8f, z - 5f, trunk, green);
            }

            GameObject player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            player.name = "Player";
            player.transform.position = new Vector3(0f, 1f, -22f);
            player.transform.localScale = new Vector3(0.72f, 1f, 0.72f);
            player.GetComponent<Renderer>().sharedMaterial = MakeMaterial("PlayerPlaceholder", new Color(0.12f, 0.35f, 0.82f));
            Object.DestroyImmediate(player.GetComponent<CapsuleCollider>());
            player.AddComponent<CharacterController>();
            AliAsan.StreetWalker.StreetWalkerController walker = player.AddComponent<AliAsan.StreetWalker.StreetWalkerController>();

            GameObject cameraObject = new GameObject("Main Camera");
            cameraObject.tag = "MainCamera";
            Camera camera = cameraObject.AddComponent<Camera>();
            camera.fieldOfView = 62f;
            camera.nearClipPlane = 0.1f;
            camera.farClipPlane = 180f;
            cameraObject.AddComponent<AudioListener>();
            AliAsan.StreetWalker.FollowCamera follow = cameraObject.AddComponent<AliAsan.StreetWalker.FollowCamera>();
            follow.Target = player.transform;

            CreateJoystick(walker);

            GameObject lightObject = new GameObject("Directional Light");
            lightObject.transform.rotation = Quaternion.Euler(48f, -28f, 0f);
            Light sun = lightObject.AddComponent<Light>();
            sun.type = LightType.Directional;
            sun.intensity = 1.1f;

            RenderSettings.ambientLight = new Color(0.56f, 0.58f, 0.62f);
            EditorSceneManager.SaveScene(scene, ScenePath);
            EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene(ScenePath, true) };

            PlayerSettings.productName = "AliAsan Street Walker";
            PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android, "com.aliasantech.streetwalker");
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            PlayerSettings.allowedAutorotateToLandscapeLeft = true;
            PlayerSettings.allowedAutorotateToLandscapeRight = true;
            PlayerSettings.allowedAutorotateToPortrait = false;
            PlayerSettings.allowedAutorotateToPortraitUpsideDown = false;

            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();
            Debug.Log("AliAsan Street Walker scene generated.");
        }

        private static Material MakeMaterial(string name, Color color)
        {
            const string folder = "Assets/Materials";
            if (!AssetDatabase.IsValidFolder(folder))
                AssetDatabase.CreateFolder("Assets", "Materials");

            string path = folder + "/" + name + ".mat";
            Material material = AssetDatabase.LoadAssetAtPath<Material>(path);
            if (material == null)
            {
                Shader shader = Shader.Find("Universal Render Pipeline/Lit");
                if (shader == null) shader = Shader.Find("Standard");
                material = new Material(shader);
                AssetDatabase.CreateAsset(material, path);
            }

            material.name = name;
            material.color = color;
            EditorUtility.SetDirty(material);
            return material;
        }
        private static GameObject Cube(string name, Vector3 position, Vector3 scale, Material material)
        {
            GameObject obj = GameObject.CreatePrimitive(PrimitiveType.Cube);
            obj.name = name;
            obj.transform.position = position;
            obj.transform.localScale = scale;
            obj.GetComponent<Renderer>().sharedMaterial = material;
            return obj;
        }

        private static void CreateBuilding(float x, float z, Material wall, Material window, int seed)
        {
            float height = 7f + Mathf.Abs(seed % 4) * 1.5f;
            Cube("Building", new Vector3(x, height * 0.5f, z), new Vector3(6f, height, 11f), wall);
            for (int floor = 1; floor < height / 2f; floor++)
            {
                for (int side = -1; side <= 1; side += 2)
                    Cube("Window", new Vector3(x + side * 3.04f, floor * 2f, z), new Vector3(0.035f, 1.05f, 1.35f), window);
            }
        }

        private static void CreateLamp(float x, float z, Material material)
        {
            GameObject pole = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            pole.name = "StreetLampPole";
            pole.transform.position = new Vector3(x, 2.4f, z);
            pole.transform.localScale = new Vector3(0.09f, 2.4f, 0.09f);
            pole.GetComponent<Renderer>().sharedMaterial = material;
            Cube("LampArm", new Vector3(x + (x < 0 ? 0.35f : -0.35f), 4.65f, z), new Vector3(0.8f, 0.08f, 0.08f), material);
            GameObject bulb = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            bulb.name = "Lamp";
            bulb.transform.position = new Vector3(x + (x < 0 ? 0.7f : -0.7f), 4.58f, z);
            bulb.transform.localScale = Vector3.one * 0.22f;
            bulb.GetComponent<Renderer>().sharedMaterial = MakeMaterial("LampBulb", new Color(1f, 0.83f, 0.52f));
        }

        private static void CreateTree(float x, float z, Material bark, Material leaves)
        {
            GameObject stem = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            stem.name = "TreeTrunk";
            stem.transform.position = new Vector3(x, 1f, z);
            stem.transform.localScale = new Vector3(0.22f, 1f, 0.22f);
            stem.GetComponent<Renderer>().sharedMaterial = bark;
            GameObject crown = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            crown.name = "TreeCrown";
            crown.transform.position = new Vector3(x, 2.6f, z);
            crown.transform.localScale = new Vector3(1.5f, 1.8f, 1.5f);
            crown.GetComponent<Renderer>().sharedMaterial = leaves;
        }

        private static void CreateJoystick(AliAsan.StreetWalker.StreetWalkerController walker)
        {
            GameObject canvasObject = new GameObject("TouchControls", typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            Canvas canvas = canvasObject.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            CanvasScaler scaler = canvasObject.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1920, 1080);

            GameObject eventObject = new GameObject("EventSystem", typeof(EventSystem), typeof(StandaloneInputModule));
            eventObject.transform.SetParent(canvasObject.transform, false);

            GameObject baseObject = new GameObject("JoystickBase", typeof(RectTransform), typeof(Image), typeof(AliAsan.StreetWalker.VirtualJoystick));
            baseObject.transform.SetParent(canvasObject.transform, false);
            RectTransform baseRect = baseObject.GetComponent<RectTransform>();
            baseRect.anchorMin = new Vector2(0f, 0f);
            baseRect.anchorMax = new Vector2(0f, 0f);
            baseRect.pivot = new Vector2(0.5f, 0.5f);
            baseRect.anchoredPosition = new Vector2(165f, 165f);
            baseRect.sizeDelta = new Vector2(230f, 230f);
            Image baseImage = baseObject.GetComponent<Image>();
            baseImage.color = new Color(0.08f, 0.1f, 0.13f, 0.48f);

            GameObject knobObject = new GameObject("JoystickHandle", typeof(RectTransform), typeof(Image));
            knobObject.transform.SetParent(baseObject.transform, false);
            RectTransform knobRect = knobObject.GetComponent<RectTransform>();
            knobRect.anchorMin = new Vector2(0.5f, 0.5f);
            knobRect.anchorMax = new Vector2(0.5f, 0.5f);
            knobRect.sizeDelta = new Vector2(92f, 92f);
            knobObject.GetComponent<Image>().color = new Color(0.9f, 0.92f, 0.96f, 0.78f);

            AliAsan.StreetWalker.VirtualJoystick joystick = baseObject.GetComponent<AliAsan.StreetWalker.VirtualJoystick>();
            joystick.Handle = knobRect;
            walker.Joystick = joystick;
        }
    }
}
#endif
