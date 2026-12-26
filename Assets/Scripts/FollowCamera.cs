using UnityEngine;

namespace AliAsan.StreetWalker
{
    public sealed class FollowCamera : MonoBehaviour
    {
        [SerializeField] private Vector3 offset = new Vector3(0f, 4.2f, -6.5f);
        [SerializeField] private float smoothSpeed = 8f;
        [SerializeField] private float lookHeight = 1.2f;

        public Transform Target { get; set; }

        private void LateUpdate()
        {
            if (Target == null)
                return;

            Vector3 desiredPosition = Target.position + Target.rotation * offset;
            transform.position = Vector3.Lerp(transform.position, desiredPosition, smoothSpeed * Time.deltaTime);
            Vector3 lookPoint = Target.position + Vector3.up * lookHeight;
            transform.rotation = Quaternion.Slerp(transform.rotation,
                Quaternion.LookRotation(lookPoint - transform.position), smoothSpeed * Time.deltaTime);
        }
    }
}
