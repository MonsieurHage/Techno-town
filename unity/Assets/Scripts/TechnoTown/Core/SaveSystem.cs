using System;
using System.Collections.Generic;
using UnityEngine;

namespace TechnoTown.Core
{
    public enum SchoolLevel { Cinquieme = 5, Quatrieme = 4, Troisieme = 3 }

    [Serializable]
    public class PlayerProfile
    {
        public string displayName = "Joueur";
        public SchoolLevel chosenLevel = SchoolLevel.Cinquieme;
    }

    [Serializable]
    public class InventorySlot
    {
        public string itemId;
        public string label;
        public int quantity = 1;
        public bool IsEmpty => string.IsNullOrEmpty(itemId);
        public void Clear() { itemId = null; label = null; quantity = 0; }
    }

    [Serializable]
    public class MissionProgress
    {
        public string missionId;
        public string status = "not_started"; // not_started, in_progress, completed
        public int hintsUsed;
        public int attempts;
        public float timeSpentSeconds;
        public string lastResult;
    }

    [Serializable]
    public class SpacedReviewEntry
    {
        public string objectiveId;
        public string nextDueIso;
        public int intervalIndex; // 0,1,2...
        public float mastery; // 0-1
    }

    [Serializable]
    public class SaveData
    {
        public int saveVersion = 1;
        public PlayerProfile profile = new PlayerProfile();
        public List<InventorySlot> inventory = new List<InventorySlot>();
        public List<MissionProgress> missions = new List<MissionProgress>();
        public List<SpacedReviewEntry> spacedReviews = new List<SpacedReviewEntry>();
        public List<string> unlockedFlags = new List<string>();
        public string lastScene;
    }

    public static class SaveSystem
    {
        private const string Key = "techno_town_save_v1";

        public static SaveData LoadOrCreate()
        {
            if (!PlayerPrefs.HasKey(Key))
            {
                var fresh = CreateDefault();
                Save(fresh);
                return fresh;
            }
            try
            {
                var json = PlayerPrefs.GetString(Key);
                var data = JsonUtility.FromJson<SaveData>(json);
                if (data == null) return CreateDefault();
                EnsureSlots(data);
                return data;
            }
            catch
            {
                return CreateDefault();
            }
        }

        public static void Save(SaveData data)
        {
            EnsureSlots(data);
            var json = JsonUtility.ToJson(data);
            PlayerPrefs.SetString(Key, json);
            PlayerPrefs.Save();
        }

        public static void Reset()
        {
            PlayerPrefs.DeleteKey(Key);
            PlayerPrefs.Save();
        }

        public static SaveData CreateDefault()
        {
            var data = new SaveData();
            EnsureSlots(data);
            return data;
        }

        public static void EnsureSlots(SaveData data)
        {
            if (data.inventory == null) data.inventory = new List<InventorySlot>();
            while (data.inventory.Count < 8) data.inventory.Add(new InventorySlot());
            if (data.inventory.Count > 8) data.inventory.RemoveRange(8, data.inventory.Count - 8);
        }
    }
}

