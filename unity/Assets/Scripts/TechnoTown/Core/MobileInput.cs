using UnityEngine;

namespace TechnoTown.Core
{
    public static class MobileInput
    {
        public static Vector2 Move;
        public static bool InteractPressed;
        public static bool JumpHeld;

        public static bool ConsumeInteract()
        {
            if (!InteractPressed) return false;
            InteractPressed = false;
            return true;
        }
    }
}
