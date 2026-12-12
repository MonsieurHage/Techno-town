using UnityEngine;

namespace TechnoTown.World
{
    // Simple third-person style controller for MVP (no Cinemachine dependency).
    [RequireComponent(typeof(CharacterController))]
    public class SimplePlayerController : MonoBehaviour
    {
        public float moveSpeed = 5f;
        public float rotationSpeed = 10f;
        public float gravity = -15f;
        public float jumpHeight = 1.2f;
        public Transform cameraTransform;

        private CharacterController _cc;
        private float _vy;
        private Vector2 _mobileMove;
        private Vector2 _mobileLook;
        public bool inputEnabled = true;

        public static SimplePlayerController Local;

        private void Awake() { _cc = GetComponent<CharacterController>(); Local = this; }
        private void Start() { if (cameraTransform == null && Camera.main != null) cameraTransform = Camera.main.transform; }

        private void Update()
        {
            if (!inputEnabled) return;
            bool grounded = _cc.isGrounded;
            if (grounded && _vy < 0) _vy = -2f;

            float h = Input.GetAxis("Horizontal") + _mobileMove.x + TechnoTown.Core.MobileInput.Move.x;
            float v = Input.GetAxis("Vertical") + _mobileMove.y + TechnoTown.Core.MobileInput.Move.y;
            Vector3 input = new Vector3(Mathf.Clamp(h,-1,1), 0, Mathf.Clamp(v,-1,1));
            if (input.sqrMagnitude > 1f) input.Normalize();

            Vector3 move = input;
            if (cameraTransform != null)
            {
                Vector3 fwd = cameraTransform.forward; fwd.y = 0; fwd.Normalize();
                Vector3 right = cameraTransform.right; right.y = 0; right.Normalize();
                move = fwd * input.z + right * input.x;
            }

            if (move.sqrMagnitude > 0.001f)
            {
                _cc.Move(move * moveSpeed * Time.deltaTime);
                var look = move; look.y = 0;
                if (look.sqrMagnitude > 0.001f)
                    transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(look), rotationSpeed * Time.deltaTime);
            }

            if ((Input.GetButtonDown("Jump") || TechnoTown.Core.MobileInput.JumpHeld) && grounded) _vy = Mathf.Sqrt(jumpHeight * -2f * gravity);
            _vy += gravity * Time.deltaTime;
            _cc.Move(Vector3.up * _vy * Time.deltaTime);
        }

        public void SetMobileMove(Vector2 v) { _mobileMove = v; }
        public void SetMobileLook(Vector2 v) { _mobileLook = v; }
    }
}



