using System;
using System.Text;
using System.Threading.Tasks;
using UnityEngine;
using UnityEngine.Networking;

namespace VilleTechno.Networking
{
    /// <summary>
    /// Client HTTP minimal vers le backend (voir docs/ARCHITECTURE.md).
    /// </summary>
    public class ApiClient : MonoBehaviour
    {
        [SerializeField] private string baseUrl = "http://localhost:3000";

        public string AccessToken { get; set; }

        public async Task<string> GetHealthAsync()
        {
            using var req = UnityWebRequest.Get($"{baseUrl}/health");
            var op = req.SendWebRequest();
            while (!op.isDone) await Task.Yield();

            if (req.result != UnityWebRequest.Result.Success)
                throw new Exception(req.error);
            return req.downloadHandler.text;
        }

        protected void SetAuthHeader(UnityWebRequest req)
        {
            if (!string.IsNullOrEmpty(AccessToken))
                req.SetRequestHeader("Authorization", $"Bearer {AccessToken}");
        }
    }
}
