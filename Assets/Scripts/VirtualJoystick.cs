using UnityEngine;
using UnityEngine.EventSystems;

namespace AliAsan.StreetWalker
{
    public sealed class VirtualJoystick : MonoBehaviour, IPointerDownHandler, IDragHandler, IPointerUpHandler
    {
        public RectTransform Handle { get; set; }
        public Vector2 Value { get; private set; }

        private RectTransform rectTransform;
        private float radius;

        private void Awake()
        {
            rectTransform = transform as RectTransform;
            radius = rectTransform != null ? rectTransform.sizeDelta.x * 0.5f : 100f;
        }

        public void OnPointerDown(PointerEventData eventData) => UpdateInput(eventData);
        public void OnDrag(PointerEventData eventData) => UpdateInput(eventData);

        public void OnPointerUp(PointerEventData eventData)
        {
            Value = Vector2.zero;
            if (Handle != null)
                Handle.anchoredPosition = Vector2.zero;
        }

        private void UpdateInput(PointerEventData eventData)
        {
            if (rectTransform == null || Handle == null)
                return;

            if (RectTransformUtility.ScreenPointToLocalPointInRectangle(
                rectTransform, eventData.position, eventData.pressEventCamera, out Vector2 local))
            {
                Vector2 clamped = Vector2.ClampMagnitude(local, radius);
                Handle.anchoredPosition = clamped;
                Value = clamped / radius;
            }
        }
    }
}
