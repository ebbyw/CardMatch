using UnityEngine;
using UnityEngine.UIElements;

public class GameMistress : MonoBehaviour {
  private const string PLAYER_WIN_COUNT_KEY = "c495af72-66d8-49fb-b0c9-68fed6b8951d";
  
  [SerializeField] private Board board;
  [SerializeField] private int boardSize;
  [SerializeField] private AudioSource victorySound;
  [SerializeField] private CardListener cardListener;
  [SerializeField] private UIDocument uiDocument;

  private int WinCount {
    get => _winCount;
    set {
      _winCount = value;
      //Update Win Count in UI
      if (_winCountLabel != null) {
        _winCountLabel.text = _winCount.ToString();
      }
    }
  }
  
  private bool _firstTimeSetupComplete;
  private int _matchPairsGoal;
  private bool _gameWon;
  private int _winCount;
  private Label _winCountLabel;
  private Button _newGame;
  private Label _pairs;
  private Label _title;
  private VisualElement _fill;
  private VisualElement _table;
  private Rect _safe;
  private Vector2Int _screen;
  private int _shownPairs = -1;

  // Start is called before the first frame update
  private void Start() {
    if (uiDocument == null) {
      uiDocument = GetComponent<UIDocument>();
    }

    SetUpUI();

    boardSize = board.maxCols * board.maxRows;
    if (boardSize % 2 != 0) {
      Debug.LogError("board size is uneven, this will block board creation");
    }

    NewGame();
  }

  private void SetUpUI() {
    var root = uiDocument.rootVisualElement;
    _table = root.Q("Table");
    _newGame = root.Q<Button>("NewGameBtn");
    _newGame.clicked += NewGame;
    _pairs = root.Q<Label>("Pairs");
    _title = root.Q<Label>("Title");
    _fill = root.Q("Fill");
    _winCountLabel = root.Q<Label>("WinCountLbl");
    WinCount = PlayerPrefs.GetInt(PLAYER_WIN_COUNT_KEY, 0);
    Layout();
  }

  private void Layout() {
    _screen = new Vector2Int(Screen.width, Screen.height);
    _safe = Screen.safeArea;
    FitTable(_screen, _safe);
  }

  public void FitTable(Vector2 screen, Rect safe) {
    // Fit a 360 x 636 board with space above and below for the HUD.
    float unit = Mathf.Min(safe.width / 392f, safe.height / 800f);
    board.Layout(screen, safe, unit);
    float panel = uiDocument.panelSettings.referenceResolution.y / screen.y;
    float scale = unit * panel;
    _table.style.width = 360;
    float height = Mathf.Min(860, safe.height / unit);
    _table.style.height = height;
    _table.style.scale = new Scale(new Vector3(scale, scale, 1));
    _table.style.left = safe.center.x * panel - 180;
    _table.style.top = (screen.y - safe.center.y) * panel - height / 2;
  }

  private void ShowProgress() {
    _shownPairs = cardListener.MatchedPairsCount;
    _pairs.text = $"{_shownPairs} / {_matchPairsGoal} pairs";
    _fill.style.width = Length.Percent(100f * _shownPairs / _matchPairsGoal);
    _title.text = _gameWon ? "You win!" : "Card Match";
    _newGame.text = _gameWon ? "Play again" : "New game";
  }

  private void Update() {
    if (_screen.x != Screen.width || _screen.y != Screen.height || _safe != Screen.safeArea) Layout();
    if (_gameWon || _shownPairs == cardListener.MatchedPairsCount) return;

    _gameWon = cardListener.MatchedPairsCount == _matchPairsGoal;
    ShowProgress();
    if (!_gameWon) return;

    WinCount++;
    PlayerPrefs.SetInt(PLAYER_WIN_COUNT_KEY, _winCount);
    //Play Win Music
    victorySound.Play();
  }

  public void NewGame() {
    _matchPairsGoal = boardSize / 2;
    victorySound.Stop();
    cardListener.Reset();
    SetupBoard();
    _gameWon = false;
    ShowProgress();
  }

  private void SetupBoard() {
    var cardDeck = BoardGenerator.CreateBoard(boardSize);
    if (cardDeck == null) {
      //we can't make the board for some reason, fallback/alert the player
      return;
    }

    board.SetCards(cardDeck, cardListener, !_firstTimeSetupComplete);
    _firstTimeSetupComplete = true;
  }
}