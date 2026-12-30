using System.Collections;
using UnityEngine;
using UnityEngine.UI;

public class Card : MonoBehaviour {
  [System.Serializable]
  private struct Picture {
    public Texture2D icon;
    public Color tint;
  }

  [SerializeField] private Picture[] pictures;
  [SerializeField] private Button cardButton;
  [SerializeField] private Image cardImage;

  public bool FaceUp;
  public char CardType { get; private set; }
  public CardListener CardListener;
  public bool Rotating { get; private set; } //used to prevent button mashing
  public bool IsMatched { get; private set; } //matched cards are out of play until the next game

  private Material _material;

  private void Awake() {
    _material = Instantiate(cardImage.material);
    cardImage.material = _material;
  }

  private void OnDestroy() {
    Destroy(_material);
  }

  public void SetFace(char cardType) {
    CardType = cardType;
    var face = pictures[BoardGenerator.CardTypes.IndexOf(cardType)];
    Debug.Assert(face.icon != null, $"Missing picture for {cardType}");
    _material.SetTexture("_PictureTex", face.icon);
    _material.SetColor("_Ink", face.tint);
  }

  public void Flip() {
    if (CardListener == null || Rotating || FaceUp || CardListener.FlippingCardsPaused) return;

    FaceUp = true;
    StartCoroutine(RotateCard(true));
    CardListener.RegisterCardFlip(this);
  }

  private IEnumerator RotateCard(bool reveal) {
    Rotating = true;
    if (reveal) CardListener.CardFlipAudioSource.Play();
    var start = transform.localRotation;
    var end = Quaternion.Euler(0, reveal ? 180 : 0, 180);
    const float duration = 0.24f;
    for (float elapsed = 0; elapsed < duration; elapsed += Time.deltaTime) {
      transform.localRotation = Quaternion.Slerp(start, end, Mathf.SmoothStep(0, 1, elapsed / duration));
      yield return null;
    }
    transform.localRotation = end;
    Rotating = false;
  }

  public void Matched() {
    IsMatched = true;
    cardButton.interactable = false;
    _material.SetFloat("_Matched", 1);
  }

  public void Reset() {
    StopAllCoroutines();
    IsMatched = false;
    FaceUp = false;
    _material.SetFloat("_Matched", 0);
    StartCoroutine(RotateCard(false));
    cardButton.interactable = true;
  }
}
