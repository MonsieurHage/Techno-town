using System;
using System.Collections.Generic;
using System.Linq;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace TechnoTown.Core
{
    public class GameManager : MonoBehaviour
    {
        public static GameManager Instance { get; private set; }

        public SaveData Save { get; private set; }
        public event Action OnSaveChanged;
        public event Action<string> OnToast;

        [Header("State")]
        public string activeMissionId;
        public bool IsPaused;

        private void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
            DontDestroyOnLoad(gameObject);
            Save = SaveSystem.LoadOrCreate();
        }

        public void NewGame(string displayName, SchoolLevel level)
        {
            Save = SaveSystem.CreateDefault();
            Save.profile.displayName = string.IsNullOrWhiteSpace(displayName) ? "Ingénieur·e" : displayName.Trim();
            Save.profile.chosenLevel = level;
            SaveSystem.Save(Save);
            OnSaveChanged?.Invoke();
        }

        public void SaveNow()
        {
            SaveSystem.Save(Save);
            OnSaveChanged?.Invoke();
        }

        public void ResetSave()
        {
            SaveSystem.Reset();
            Save = SaveSystem.LoadOrCreate();
            OnSaveChanged?.Invoke();
        }

        public MissionProgress GetOrCreateMissionProgress(string missionId)
        {
            var p = Save.missions.FirstOrDefault(m => m.missionId == missionId);
            if (p == null)
            {
                p = new MissionProgress { missionId = missionId, status = "not_started" };
                Save.missions.Add(p);
            }
            return p;
        }

        public bool IsMissionCompleted(string missionId)
        {
            var p = Save.missions.FirstOrDefault(m => m.missionId == missionId);
            return p != null && p.status == "completed";
        }

        public int CompletedMissionCount() => Save.missions.Count(m => m.status == "completed");

        public void StartMission(string missionId)
        {
            var p = GetOrCreateMissionProgress(missionId);
            if (p.status != "completed") p.status = "in_progress";
            activeMissionId = missionId;
            SaveNow();
            Toast("Mission acceptée : consulte l'objectif.");
        }

        public void CompleteMission(string missionId, float timeSpentSeconds, int hintsUsed, int attempts)
        {
            var p = GetOrCreateMissionProgress(missionId);
            p.status = "completed";
            p.timeSpentSeconds += timeSpentSeconds;
            p.hintsUsed += hintsUsed;
            p.attempts += attempts;
            p.lastResult = "success";
            if (activeMissionId == missionId) activeMissionId = null;

            // spaced repetition: schedule a review for this mission's objective
            ScheduleReview("obj_" + missionId, 0.6f);
            SaveNow();
            Toast("Mission réussie ! La ville évolue.");
        }

        public void RecordMissionAttempt(string missionId, bool success, string errorTag = null)
        {
            var p = GetOrCreateMissionProgress(missionId);
            p.attempts += 1;
            p.lastResult = success ? "success" : "fail:" + (errorTag ?? "unknown");
            if (!success)
            {
                // on failure, keep review sooner
                ScheduleReview("obj_" + missionId, 0.25f, sooner: true);
            }
            SaveNow();
        }

        public void UseHint(string missionId)
        {
            var p = GetOrCreateMissionProgress(missionId);
            p.hintsUsed += 1;
            SaveNow();
        }

        public void AddItem(string itemId, string label, int quantity = 1)
        {
            var existing = Save.inventory.FirstOrDefault(s => s.itemId == itemId);
            if (existing != null) { existing.quantity += quantity; SaveNow(); Toast("Objet reçu : " + label); return; }
            var slot = Save.inventory.FirstOrDefault(s => s.IsEmpty);
            if (slot == null) { Toast("Inventaire plein (8 emplacements)."); return; }
            slot.itemId = itemId; slot.label = label; slot.quantity = quantity;
            SaveNow();
            Toast("Objet reçu : " + label);
        }

        public bool HasItem(string itemId) => Save.inventory.Any(s => s.itemId == itemId && s.quantity > 0);

        public bool ConsumeItem(string itemId, int quantity = 1)
        {
            var slot = Save.inventory.FirstOrDefault(s => s.itemId == itemId && s.quantity >= quantity);
            if (slot == null) return false;
            slot.quantity -= quantity;
            if (slot.quantity <= 0) slot.Clear();
            SaveNow();
            return true;
        }

        public void UnlockFlag(string flag)
        {
            if (!Save.unlockedFlags.Contains(flag)) { Save.unlockedFlags.Add(flag); SaveNow(); }
        }

        public bool HasFlag(string flag) => Save.unlockedFlags.Contains(flag);

        public void Toast(string msg)
        {
            Debug.Log("[TechnoTown] " + msg);
            OnToast?.Invoke(msg);
        }

        public List<SpacedReviewEntry> GetDueReviews()
        {
            var now = DateTime.UtcNow;
            return Save.spacedReviews.Where(r =>
            {
                if (DateTime.TryParse(r.nextDueIso, null, System.Globalization.DateTimeStyles.RoundtripKind, out var due))
                    return due <= now;
                return true;
            }).ToList();
        }

        private void ScheduleReview(string objectiveId, float mastery, bool sooner = false)
        {
            var entry = Save.spacedReviews.FirstOrDefault(r => r.objectiveId == objectiveId);
            if (entry == null)
            {
                entry = new SpacedReviewEntry { objectiveId = objectiveId, intervalIndex = 0, mastery = mastery };
                Save.spacedReviews.Add(entry);
            }
            else
            {
                entry.mastery = Mathf.Clamp01((entry.mastery + mastery) * 0.5f);
                entry.intervalIndex = sooner ? 0 : Mathf.Min(entry.intervalIndex + 1, 5);
            }
            // simple adaptive intervals (minutes for MVP demo; would be days in prod)
            int[] minutes = new[] { 2, 10, 30, 120, 480, 1440 };
            int idx = Mathf.Clamp(entry.intervalIndex, 0, minutes.Length - 1);
            entry.nextDueIso = DateTime.UtcNow.AddMinutes(minutes[idx]).ToString("o");
        }

        public void LoadScene(string sceneName)
        {
            Save.lastScene = sceneName;
            SaveSystem.Save(Save);
            SceneManager.LoadScene(sceneName);
        }
    }
}

