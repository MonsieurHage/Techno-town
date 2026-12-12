using UnityEngine;

namespace TechnoTown.World
{
    // Simple orbit camera for MVP (mouse + touch drag on right side)
    public class SimpleOrbitCamera : MonoBehaviour
    {
        public Transform target;
        public Vector3 offset = new Vector3(0, 2.0f, -4.5f);
        public float followSmooth = 8f;
        public float lookSpeed = 120f;
        public float minPitch = -10f;
        public float maxPitch = 55f;
        public bool enableMouseLook = true;

        private float _yaw = 0f;
        private float _pitch = 15f;

        private void LateUpdate()
        {
            if (target == null) return;
            if (enableMouseLook && Input.GetMouseButton(1))
            {
                _yaw += Input.GetAxis("Mouse X") * lookSpeed * Time.deltaTime;
                _pitch -= Input.GetAxis("Mouse Y") * lookSpeed * Time.deltaTime;
                _pitch = Mathf.Clamp(_pitch, minPitch, maxPitch);
            }
            var rot = Quaternion.Euler(_pitch, _yaw, 0);
            var desired = target.position + rot * offset;
            transform.position = Vector3.Lerp(transform.position, desired, followSmooth * Time.deltaTime);
            transform.LookAt(target.position + Vector3.up * 1.4f);
        }

        public void ApplyLookDelta(Vector2 deltaPixels)
        {
            _yaw += deltaPixels.x * lookSpeed * 0.02f;
            _pitch -= deltaPixels.y * lookSpeed * 0.02f;
            _pitch = Mathf.Clamp(_pitch, minPitch, maxPitch);
        }
    }
}


