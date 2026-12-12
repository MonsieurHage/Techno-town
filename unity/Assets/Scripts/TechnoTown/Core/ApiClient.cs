using System.Text;
using UnityEngine;
using UnityEngine.Networking;

namespace TechnoTown.Core
{
    // Minimal optional backend client (MVP). Local save remains the source of truth.
    public class ApiClient : MonoBehaviour
    {
        public static ApiClient Instance { get; private set; }
        [Header("Backend (optional)")]
        public string baseUrl = "http://localhost:3000";
        public string accessToken;
        public string refreshToken;

        private void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
            DontDestroyOnLoad(gameObject);
        }

        public void Configure(string baseUrlValue, string access, string refresh)
        {
            baseUrl = baseUrlValue.TrimEnd('/');
            accessToken = access;
            refreshToken = refresh;
        }

        public UnityWebRequest AuthorizedPostJson(string path, string json)
        {
            var req = new UnityWebRequest(baseUrl + path, "POST");
            byte[] body = Encoding.UTF8.GetBytes(json);
            req.uploadHandler = new UploadHandlerRaw(body);
            req.downloadHandler = new DownloadHandlerBuffer();
            req.SetRequestHeader("Content-Type", "application/json");
            if (!string.IsNullOrEmpty(accessToken)) req.SetRequestHeader("Authorization", "Bearer " + accessToken);
            return req;
        }
    }
}
