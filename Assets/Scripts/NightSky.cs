using UnityEngine;
using UnityEngine.UI;

public class NightSky : Graphic {
  protected override void OnPopulateMesh(VertexHelper mesh) {
    mesh.Clear();
    var rect = rectTransform.rect;
    var top = new Color32(20, 18, 54, 255);
    var bottom = new Color32(57, 42, 101, 255);
    Quad(mesh, rect, bottom, top);

    var random = new System.Random(47);
    for (int i = 0; i < 180; i++) {
      float x = rect.x + (float)random.NextDouble() * rect.width;
      float y = rect.y + (float)random.NextDouble() * rect.height;
      float r = rect.height * (i % 5 == 0 ? .0016f : .0009f);
      var color = new Color32(183, 182, 255, (byte)random.Next(60, 175));
      float arm = i % 5 == 0 ? r * 2.6f : r;
      Quad(mesh, new Rect(x-arm, y-r, arm*2, r*2), color, color);
      if (arm > r) Quad(mesh, new Rect(x-r, y-arm, r*2, arm*2), color, color);
    }
  }

  private static void Quad(VertexHelper mesh, Rect rect, Color32 bottom, Color32 top) {
    int n = mesh.currentVertCount;
    mesh.AddVert(new Vector3(rect.xMin, rect.yMin), bottom, Vector2.zero);
    mesh.AddVert(new Vector3(rect.xMin, rect.yMax), top, Vector2.zero);
    mesh.AddVert(new Vector3(rect.xMax, rect.yMax), top, Vector2.zero);
    mesh.AddVert(new Vector3(rect.xMax, rect.yMin), bottom, Vector2.zero);
    mesh.AddTriangle(n, n+1, n+2);
    mesh.AddTriangle(n+2, n+3, n);
  }
}
