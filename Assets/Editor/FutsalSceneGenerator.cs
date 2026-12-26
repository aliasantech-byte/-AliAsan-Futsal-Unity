#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace AliAsan.Futsal.Editor
{
    public static class FutsalSceneGenerator
    {
        private const string SceneFolder = "Assets/Scenes";
        private const string ScenePath = SceneFolder + "/Main.unity";

        [MenuItem("Tools/AliAsan/Generate Futsal Scene")]
        public static void Generate()
        {
            if (!AssetDatabase.IsValidFolder(SceneFolder))
                AssetDatabase.CreateFolder("Assets", "Scenes");

            Scene scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);

            CreateMaterial("PitchGreen", new Color(0.08f, 0.34f, 0.18f));
            Material lineMaterial = CreateMaterial("LineWhite", Color.white);
            CreateMaterial("GoalWhite", new Color(0.92f, 0.94f, 0.96f));
            CreateMaterial("BallMaterial", new Color(0.95f, 0.82f, 0.12f));

            CreateCube("Court", new Vector3(0f, -0.15f, 0f), new Vector3(20f, 0.3f, 32f), "PitchGreen");
            CreateCube("CenterLine", new Vector3(0f, 0.012f, 0f), new Vector3(20f, 0.025f, 0.12f), "LineWhite");
            CreateCircle("CenterCircle", Vector3.zero, 3f, lineMaterial);

            CreateCube("LeftTouchLine", new Vector3(-9.9f, 0.02f, 0f), new Vector3(0.12f, 0.03f, 32f), "LineWhite");
            CreateCube("RightTouchLine", new Vector3(9.9f, 0.02f, 0f), new Vector3(0.12f, 0.03f, 32f), "LineWhite");
            CreateCube("NearEndLine", new Vector3(0f, 0.02f, -15.9f), new Vector3(20f, 0.03f, 0.12f), "LineWhite");
            CreateCube("FarEndLine", new Vector3(0f, 0.02f, 15.9f), new Vector3(20f, 0.03f, 0.12f), "LineWhite");

            CreatePenaltyArea(-1f, -11.5f, lineMaterial);
            CreatePenaltyArea(1f, 11.5f, lineMaterial);
            CreateGoal(0f, -16.3f);
            CreateGoal(0f, 16.3f);

            GameObject ball = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            ball.name = "FutsalBall";
            ball.transform.position = new Vector3(0f, 0.45f, 0f);
            ball.transform.localScale = Vector3.one * 0.42f;
            ball.GetComponent<Renderer>().sharedMaterial = AssetDatabase.LoadAssetAtPath<Material>("Assets/Materials/BallMaterial.mat");
            Rigidbody rb = ball.AddComponent<Rigidbody>();
            rb.mass = 0.43f;
            ball.AddComponent<AliAsan.Futsal.FutsalBallController>();

            GameObject manager = new GameObject("MatchManager");
            manager.AddComponent<AliAsan.Futsal.MatchManager>();

            GameObject cameraObject = new GameObject("Main Camera");
            cameraObject.tag = "MainCamera";
            cameraObject.transform.position = new Vector3(0f, 13f, -23f);
            cameraObject.transform.rotation = Quaternion.Euler(27f, 0f, 0f);
            Camera camera = cameraObject.AddComponent<Camera>();
            camera.fieldOfView = 58f;
            camera.nearClipPlane = 0.1f;
            camera.farClipPlane = 150f;
            cameraObject.AddComponent<AudioListener>();

            GameObject lightObject = new GameObject("Directional Light");
            lightObject.transform.rotation = Quaternion.Euler(50f, -30f, 0f);
            Light light = lightObject.AddComponent<Light>();
            light.type = LightType.Directional;
            light.intensity = 1.15f;

            EditorSceneManager.SaveScene(scene, ScenePath);
            EditorBuildSettings.scenes = new[]
            {
                new EditorBuildSettingsScene(ScenePath, true)
            };

            PlayerSettings.productName = "AliAsan Futsal";
            PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android, "com.aliasantech.futsalunity");
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            PlayerSettings.allowedAutorotateToLandscapeLeft = true;
            PlayerSettings.allowedAutorotateToLandscapeRight = true;
            PlayerSettings.allowedAutorotateToPortrait = false;
            PlayerSettings.allowedAutorotateToPortraitUpsideDown = false;

            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();
            Debug.Log("AliAsan Futsal starter scene generated successfully.");
        }

        private static Material CreateMaterial(string materialName, Color color)
        {
            string folder = "Assets/Materials";
            if (!AssetDatabase.IsValidFolder(folder))
                AssetDatabase.CreateFolder("Assets", "Materials");

            string path = folder + "/" + materialName + ".mat";
            Material existing = AssetDatabase.LoadAssetAtPath<Material>(path);
            if (existing != null)
            {
                existing.color = color;
                EditorUtility.SetDirty(existing);
                return existing;
            }

            Shader shader = Shader.Find("Universal Render Pipeline/Lit");
            if (shader == null)
                shader = Shader.Find("Standard");

            Material material = new Material(shader);
            material.color = color;
            AssetDatabase.CreateAsset(material, path);
            return material;
        }

        private static void CreateCube(string objectName, Vector3 position, Vector3 scale, string materialName)
        {
            GameObject cube = GameObject.CreatePrimitive(PrimitiveType.Cube);
            cube.name = objectName;
            cube.transform.position = position;
            cube.transform.localScale = scale;
            Material material = AssetDatabase.LoadAssetAtPath<Material>("Assets/Materials/" + materialName + ".mat");
            if (material != null)
                cube.GetComponent<Renderer>().sharedMaterial = material;
        }

        private static void CreateCircle(string objectName, Vector3 center, float radius, Material material)
        {
            GameObject circle = new GameObject(objectName);
            LineRenderer line = circle.AddComponent<LineRenderer>();
            line.useWorldSpace = true;
            line.loop = true;
            line.positionCount = 64;
            line.startWidth = 0.045f;
            line.endWidth = 0.045f;
            line.sharedMaterial = material;

            for (int i = 0; i < 64; i++)
            {
                float angle = i * Mathf.PI * 2f / 64f;
                line.SetPosition(i, center + new Vector3(Mathf.Cos(angle) * radius, 0.035f, Mathf.Sin(angle) * radius));
            }
        }

        private static void CreatePenaltyArea(int direction, float centerZ, Material material)
        {
            float edgeZ = centerZ + (direction < 0 ? 2.8f : -2.8f);
            float sideZ = centerZ + (direction < 0 ? 2.8f : -2.8f);
            CreateCube("PenaltyAreaTop", new Vector3(0f, 0.035f, sideZ), new Vector3(10f, 0.04f, 0.06f), "LineWhite");
            CreateCube("PenaltyAreaLeft", new Vector3(-5f, 0.035f, (centerZ + edgeZ) * 0.5f), new Vector3(0.06f, 0.04f, 2.8f), "LineWhite");
            CreateCube("PenaltyAreaRight", new Vector3(5f, 0.035f, (centerZ + edgeZ) * 0.5f), new Vector3(0.06f, 0.04f, 2.8f), "LineWhite");
        }

        private static void CreateGoal(float centerX, float z)
        {
            Material goalMaterial = AssetDatabase.LoadAssetAtPath<Material>("Assets/Materials/GoalWhite.mat");
            CreateGoalPost(new Vector3(centerX - 1.5f, 0.8f, z), goalMaterial, "GoalPostLeft");
            CreateGoalPost(new Vector3(centerX + 1.5f, 0.8f, z), goalMaterial, "GoalPostRight");
            CreateGoalPost(new Vector3(centerX, 1.6f, z), goalMaterial, "GoalCrossbar");
        }

        private static void CreateGoalPost(Vector3 position, Material material, string objectName)
        {
            GameObject post = GameObject.CreatePrimitive(PrimitiveType.Cube);
            post.name = objectName;
            post.transform.position = position;
            post.transform.localScale = objectName == "GoalCrossbar"
                ? new Vector3(3.1f, 0.12f, 0.12f)
                : new Vector3(0.12f, 1.6f, 0.12f);
            post.GetComponent<Renderer>().sharedMaterial = material;
        }
    }
}
#endif
