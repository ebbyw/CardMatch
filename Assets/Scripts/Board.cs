using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class Board : MonoBehaviour {
  [SerializeField] private Card cardPrefab;
  [SerializeField] private GridLayoutGroup boardGridLayout;
  [SerializeField] public int maxCols;
  [SerializeField] public int maxRows;

  private readonly List<Card> _cards = new();

  // The orthographic camera shows 100 world units vertically.
  public void Layout(Vector2 screen, Rect safe, float unit) {
    float world = Camera.main.orthographicSize * 2 / screen.y;
    var grid = (RectTransform)boardGridLayout.transform;
    grid.anchoredPosition = (safe.center - screen / 2) * world;
    grid.sizeDelta = new Vector2(360, 636) * (unit * world);
    boardGridLayout.cellSize = Vector2.one * (84 * unit * world);
    boardGridLayout.spacing = Vector2.one * (8 * unit * world);
    ((RectTransform)grid.parent).sizeDelta = screen * world;
  }

  public void SetCards (char[] deck, CardListener cardListener, bool firstTime) {
    if (!firstTime) {
      ResetBoard();
    }

    var deckSize = deck.Length;
    var rowNum = deckSize / maxCols;
    if (rowNum > maxRows) {
      Debug.LogError("There are too many cards in the deck, cannot make a properly sized board");
    }

    for (var i = 0; i < deckSize; i++) {
      var card = firstTime ?
        Instantiate(cardPrefab, boardGridLayout.transform) :
        _cards[i];
      if (firstTime) {
        card.CardListener = cardListener;
        _cards.Add(card);
      }

      card.SetFace(deck[i]);
    }
  }

  private void ResetBoard() {
    foreach (var card in _cards) {
      card.Reset();
    }
  }
}