Shader "F4BY/Fish02"
{
  Properties
  {
    _MainTex ("MainTex", 2D) = "white" {}
    _Color ("Color", Color) = (0.5,0.5,0.5,1)
    _BackFace ("BackFace", Range(-2, 2)) = 2
    _Flow_Tex ("Flow_Tex", 2D) = "white" {}
    _Flow_Color ("Flow_Color", Color) = (0.5,0.5,0.5,1)
    _U ("U", float) = 0
    _V ("V", float) = 0
    _Mask ("Mask", 2D) = "white" {}
    [HideInInspector] _Cutoff ("Alpha cutoff", Range(0, 1)) = 0.5
  }
  SubShader
  {
    Tags
    { 
      "QUEUE" = "AlphaTest"
      "RenderType" = "TransparentCutout"
    }
    Pass // ind: 1, name: FORWARD
    {
      Name "FORWARD"
      Tags
      { 
        "LIGHTMODE" = "FORWARDBASE"
        "QUEUE" = "AlphaTest"
        "RenderType" = "TransparentCutout"
        "SHADOWSUPPORT" = "true"
      }
      Cull Off
      // m_ProgramMask = 6
      CGPROGRAM
      #pragma multi_compile DIRECTIONAL
      //#pragma target 4.0
      
      #pragma vertex vert
      #pragma fragment frag
      
      #include "UnityCG.cginc"
      
      
      #define CODE_BLOCK_VERTEX
      
      
      uniform float4 unity_ObjectToWorld[4];
      
      uniform float4 unity_MatrixVP[4];
      
      uniform float4 _Time;
      
      uniform float4 _TimeEditor;
      
      uniform float4 _MainTex_ST;
      
      uniform float4 _Color;
      
      uniform float _BackFace;
      
      uniform float4 _Flow_Tex_ST;
      
      uniform float4 _Flow_Color;
      
      uniform float4 _Mask_ST;
      
      uniform float _V;
      
      uniform float _U;
      
      uniform sampler2D _MainTex;
      
      uniform sampler2D _Flow_Tex;
      
      uniform sampler2D _Mask;
      
      
      
      struct appdata_t
      {
          
          float4 vertex : POSITION0;
          
          float2 texcoord : TEXCOORD0;
          
          float4 color : COLOR0;
      
      };
      
      
      struct OUT_Data_Vert
      {
          
          float2 texcoord : TEXCOORD0;
          
          float4 color : COLOR0;
          
          float4 vertex : SV_POSITION;
      
      };
      
      
      struct v2f
      {
          
          float2 texcoord : TEXCOORD0;
          
          float4 color : COLOR0;
      
      };
      
      
      struct OUT_Data_Frag
      {
          
          float4 color : SV_Target0;
      
      };
      
      
      float4 u_xlat0;
      
      float4 u_xlat1;
      
      OUT_Data_Vert vert(appdata_t in_v)
      {
          
          u_xlat0 = in_v.vertex.yyyy * unity_ObjectToWorld[1];
          
          u_xlat0 = unity_ObjectToWorld[0] * in_v.vertex.xxxx + u_xlat0;
          
          u_xlat0 = unity_ObjectToWorld[2] * in_v.vertex.zzzz + u_xlat0;
          
          u_xlat0 = u_xlat0 + unity_ObjectToWorld[3];
          
          u_xlat1 = u_xlat0.yyyy * unity_MatrixVP[1];
          
          u_xlat1 = unity_MatrixVP[0] * u_xlat0.xxxx + u_xlat1;
          
          u_xlat1 = unity_MatrixVP[2] * u_xlat0.zzzz + u_xlat1;
          
          out_v.vertex = unity_MatrixVP[3] * u_xlat0.wwww + u_xlat1;
          
          out_v.texcoord.xy = in_v.texcoord.xy;
          
          out_v.color = in_v.color;
          
          return;
      
      }
      
      
      #define CODE_BLOCK_FRAGMENT
      
      
      
      
      float4 u_xlat0_d;
      
      float4 u_xlat1_d;
      
      float4 u_xlat10_1;
      
      float2 u_xlat2;
      
      float3 u_xlat10_2;
      
      float u_xlat9;
      
      int u_xlatb9;
      
      OUT_Data_Frag frag(v2f in_f)
      {
          
          u_xlat0_d.xy = in_f.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
          
          u_xlat0_d = texture2D(_MainTex, u_xlat0_d.xy);
          
          u_xlat0_d.xyz = u_xlat0_d.xyz * _Color.xyz;
          
          u_xlat0_d = u_xlat0_d * in_f.color;
          
          u_xlat1_d.x = u_xlat0_d.w * _Color.w + -0.5;
          
          u_xlat9 = u_xlat0_d.w * _Color.w;
          
          u_xlat0_d.xyz = float3(u_xlat9) * u_xlat0_d.xyz;
          
          u_xlatb9 = u_xlat1_d.x<0.0;
          
          if(u_xlatb9)
      {
              discard;
      }
          
          u_xlat9 = _Time.y + _TimeEditor.y;
          
          u_xlat1_d.xy = float2(_U, _V) * float2(u_xlat9) + in_f.texcoord.xy;
          
          u_xlat1_d.xy = u_xlat1_d.xy * _Flow_Tex_ST.xy + _Flow_Tex_ST.zw;
          
          u_xlat10_1 = texture2D(_Flow_Tex, u_xlat1_d.xy);
          
          u_xlat1_d = u_xlat10_1 * _Flow_Color;
          
          u_xlat1_d.xyz = u_xlat1_d.www * u_xlat1_d.xyz;
          
          u_xlat2.xy = in_f.texcoord.xy * _Mask_ST.xy + _Mask_ST.zw;
          
          u_xlat10_2.xyz = texture2D(_Mask, u_xlat2.xy).xyz;
          
          u_xlat1_d.xyz = u_xlat1_d.xyz * u_xlat10_2.xyz + u_xlat0_d.xyz;
          
          u_xlat9 = ((gl_FrontFacing ? 1 : 0) != 0) ? 1.0 : 2.0;
          
          u_xlat9 = u_xlat9 * (-_BackFace) + _BackFace;
          
          out_f.color.xyz = float3(u_xlat9) * u_xlat0_d.xyz + u_xlat1_d.xyz;
          
          out_f.color.w = 1.0;
          
          return;
      
      }
      
      
      ENDCG
      
    } // end phase
    Pass // ind: 2, name: ShadowCaster
    {
      Name "ShadowCaster"
      Tags
      { 
        "LIGHTMODE" = "SHADOWCASTER"
        "QUEUE" = "AlphaTest"
        "RenderType" = "TransparentCutout"
        "SHADOWSUPPORT" = "true"
      }
      Cull Off
      Offset 1, 1
      // m_ProgramMask = 6
      CGPROGRAM
      #pragma multi_compile SHADOWS_DEPTH
      //#pragma target 4.0
      
      #pragma vertex vert
      #pragma fragment frag
      
      #include "UnityCG.cginc"
      
      
      #define CODE_BLOCK_VERTEX
      
      
      uniform float4 unity_LightShadowBias;
      
      uniform float4 unity_ObjectToWorld[4];
      
      uniform float4 unity_MatrixVP[4];
      
      uniform float4 _MainTex_ST;
      
      uniform float4 _Color;
      
      uniform sampler2D _MainTex;
      
      
      
      struct appdata_t
      {
          
          float4 vertex : POSITION0;
          
          float2 texcoord : TEXCOORD0;
          
          float4 color : COLOR0;
      
      };
      
      
      struct OUT_Data_Vert
      {
          
          float2 texcoord1 : TEXCOORD1;
          
          float4 color : COLOR0;
          
          float4 vertex : SV_POSITION;
      
      };
      
      
      struct v2f
      {
          
          float2 texcoord1 : TEXCOORD1;
          
          float4 color : COLOR0;
      
      };
      
      
      struct OUT_Data_Frag
      {
          
          float4 color : SV_Target0;
      
      };
      
      
      float4 u_xlat0;
      
      float4 u_xlat1;
      
      float u_xlat4;
      
      OUT_Data_Vert vert(appdata_t in_v)
      {
          
          u_xlat0 = in_v.vertex.yyyy * unity_ObjectToWorld[1];
          
          u_xlat0 = unity_ObjectToWorld[0] * in_v.vertex.xxxx + u_xlat0;
          
          u_xlat0 = unity_ObjectToWorld[2] * in_v.vertex.zzzz + u_xlat0;
          
          u_xlat0 = u_xlat0 + unity_ObjectToWorld[3];
          
          u_xlat1 = u_xlat0.yyyy * unity_MatrixVP[1];
          
          u_xlat1 = unity_MatrixVP[0] * u_xlat0.xxxx + u_xlat1;
          
          u_xlat1 = unity_MatrixVP[2] * u_xlat0.zzzz + u_xlat1;
          
          u_xlat0 = unity_MatrixVP[3] * u_xlat0.wwww + u_xlat1;
          
          u_xlat1.x = unity_LightShadowBias.x / u_xlat0.w;
          
          u_xlat1.x = clamp(u_xlat1.x, 0.0, 1.0);
          
          u_xlat4 = u_xlat0.z + u_xlat1.x;
          
          u_xlat1.x = max((-u_xlat0.w), u_xlat4);
          
          out_v.vertex.xyw = u_xlat0.xyw;
          
          u_xlat0.x = (-u_xlat4) + u_xlat1.x;
          
          out_v.vertex.z = unity_LightShadowBias.y * u_xlat0.x + u_xlat4;
          
          out_v.texcoord1.xy = in_v.texcoord.xy;
          
          out_v.color = in_v.color;
          
          return;
      
      }
      
      
      #define CODE_BLOCK_FRAGMENT
      
      
      
      
      float2 u_xlat0_d;
      
      float u_xlat10_0;
      
      int u_xlatb0;
      
      OUT_Data_Frag frag(v2f in_f)
      {
          
          u_xlat0_d.xy = in_f.texcoord1.xy * _MainTex_ST.xy + _MainTex_ST.zw;
          
          u_xlat10_0 = texture2D(_MainTex, u_xlat0_d.xy).w;
          
          u_xlat0_d.x = u_xlat10_0 * in_f.color.w;
          
          u_xlat0_d.x = u_xlat0_d.x * _Color.w + -0.5;
          
          u_xlatb0 = u_xlat0_d.x<0.0;
          
          if(u_xlatb0)
      {
              discard;
      }
          
          out_f.color = float4(0.0, 0.0, 0.0, 0.0);
          
          return;
      
      }
      
      
      ENDCG
      
    } // end phase
  }
  FallBack "Diffuse"
}
