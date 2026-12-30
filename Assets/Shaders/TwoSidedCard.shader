Shader "CardMatch/TwoSidedCard" {
  Properties {
    [PerRendererData] _MainTex ("Sprite (unused, for UGUI)", 2D) = "white" {}
    _Star ("Back", 2D) = "white" {}
    _PictureTex ("Picture", 2D) = "white" {}
    _Ink ("Picture tint", Color) = (1,1,1,1)
    _Matched ("Matched", Float) = 0
    _Color ("Tint", Color) = (1,1,1,1)

    // Standard UGUI stencil/mask plumbing so the shader behaves under a Mask.
    _StencilComp ("Stencil Comparison", Float) = 8
    _Stencil ("Stencil ID", Float) = 0
    _StencilOp ("Stencil Operation", Float) = 0
    _StencilWriteMask ("Stencil Write Mask", Float) = 255
    _StencilReadMask ("Stencil Read Mask", Float) = 255
    _ColorMask ("Color Mask", Float) = 15
  }

  SubShader {
    Tags {
      "Queue" = "Transparent"
      "IgnoreProjector" = "True"
      "RenderType" = "Transparent"
      "PreviewType" = "Plane"
      "CanUseSpriteAtlas" = "True"
    }

    Stencil {
      Ref [_Stencil]
      Comp [_StencilComp]
      Pass [_StencilOp]
      ReadMask [_StencilReadMask]
      WriteMask [_StencilWriteMask]
    }

    Cull Off            // two-sided: we need the back face
    Lighting Off
    ZWrite Off
    ZTest [unity_GUIZTestMode]
    Blend SrcAlpha OneMinusSrcAlpha
    ColorMask [_ColorMask]

    Pass {
      CGPROGRAM
      #pragma vertex vert
      #pragma fragment frag
      #include "UnityCG.cginc"

      struct appdata {
        float4 vertex : POSITION;
        float4 color  : COLOR;
        float2 uv     : TEXCOORD0;
      };

      struct v2f {
        float4 vertex : SV_POSITION;
        fixed4 color  : COLOR;
        float2 uv     : TEXCOORD0;
      };

      sampler2D _Star, _PictureTex;
      fixed4 _Color, _Ink;
      float _Matched;

      v2f vert (appdata v) {
        v2f o;
        o.vertex = UnityObjectToClipPos(v.vertex);
        o.uv = v.uv;
        o.color = v.color * _Color;
        return o;
      }

      // Pixel coordinates keep the bevel and the 16px artwork on the same grid.
      fixed4 frag (v2f i, float facing : VFACE) : SV_Target {
        bool hidden = facing > 0;
        float2 uv = float2(hidden ? 1-i.uv.x : i.uv.x, 1-i.uv.y);
        float2 p = floor(uv * 32) - 15.5;
        float2 a = abs(p);
        float edge = max(max(a.x, a.y), a.x + a.y - 12.5);
        clip(15.6 - edge);
        fixed3 rim = hidden ? fixed3(.55,.62,1) : lerp(fixed3(1,.76,.34),fixed3(.31,.87,.76),_Matched);
        fixed3 base = hidden ? lerp(fixed3(.20,.19,.52),fixed3(.36,.35,.76),uv.y)
                             : lerp(fixed3(1,.95,.82),fixed3(.80,.98,.93),_Matched);
        if (p.y < -13 || (p.y < -10 && edge >= 15)) base = rim * .52;
        else if (edge >= 15) base = rim;
        else if (edge >= 14 && p.y > 11) base = rim * 1.16;
        else if (hidden && abs(edge-12.5) < .6) base += .095;

        float scale = hidden ? 1 : 1.25;
        float2 st = (p - float2(0,1)) / (16 * scale) + .5;
        fixed4 icon = hidden ? tex2D(_Star,st) : tex2D(_PictureTex,st);
        fixed3 ink = hidden ? fixed3(1,.84,.43) : _Ink.rgb;
        if (all(st >= 0) && all(st < 1))
          base = lerp(base, lerp(fixed3(.105,.08,.24),ink,icon.r),icon.a);
        float2 spark = abs(a - float2(9.5,9.5));
        if (hidden && spark.x + spark.y <= (p.x*p.y > 0 ? 1 : 0)) base = rim * 1.35;
        return fixed4(base,1) * i.color;
      }
      ENDCG
    }
  }
}
