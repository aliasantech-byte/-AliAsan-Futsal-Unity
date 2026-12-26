using UnityEngine;

namespace AliAsan.Futsal
{
    [RequireComponent(typeof(Rigidbody))]
    public sealed class FutsalBallController : MonoBehaviour
    {
        [SerializeField] private float maxSpeed = 22f;

        private Rigidbody body;

        public Vector3 Velocity => body != null ? body.linearVelocity : Vector3.zero;

        private void Awake()
        {
            body = GetComponent<Rigidbody>();
            body.mass = 0.43f;
            body.linearDamping = 0.12f;
            body.angularDamping = 0.08f;
            body.interpolation = RigidbodyInterpolation.Interpolate;
            body.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;
        }

        public void Kick(Vector3 direction, float power)
        {
            if (body == null || direction.sqrMagnitude < 0.001f)
                return;

            body.AddForce(direction.normalized * Mathf.Clamp(power, 0f, maxSpeed), ForceMode.Impulse);
        }

        public void StopBall()
        {
            if (body == null)
                return;

            body.linearVelocity = Vector3.zero;
            body.angularVelocity = Vector3.zero;
        }
    }
}
