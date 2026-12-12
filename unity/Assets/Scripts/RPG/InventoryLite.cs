using System.Collections.Generic;
using UnityEngine;

namespace VilleTechno.RPG
{
    /// <summary>
    /// Inventaire léger MVP : 8 slots, objets identifiés par id.
    /// </summary>
    public class InventoryLite : MonoBehaviour
    {
        public const int SlotCount = 8;

        [SerializeField] private List<string> slots = new List<string>();

        public IReadOnlyList<string> Slots => slots;

        public bool TryAdd(string itemId)
        {
            if (slots.Count >= SlotCount) return false;
            slots.Add(itemId);
            return true;
        }

        public bool RemoveAt(int index)
        {
            if (index < 0 || index >= slots.Count) return false;
            slots.RemoveAt(index);
            return true;
        }
    }
}
