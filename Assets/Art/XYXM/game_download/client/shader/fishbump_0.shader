Shader "Fishing3D/Fish/Opaque Bump" {
	Properties {
		_Color ("主色调", Vector) = (1,1,1,1)
		_SpecColor ("高光颜色", Vector) = (1,1,1,1)
		_FlowColor ("流动颜色", Vector) = (1,1,1,1)
		_GrayValue ("GrayValue", Range(0, 1)) = 0
		_HitColorValue ("击中颜色显示", Range(0, 1)) = 0
		_HitSaturation ("击中颜色饱和", Range(-10, 10)) = 0.2
		_HitColor ("击中最终颜色", Vector) = (1,0,0,1)
		_PreHitColor ("pre hit color", Vector) = (1,0,0,1)
		_TestGrayFlag ("gray flag", Range(0, 1)) = 1
		_TestGrayColor ("gray color", Vector) = (0.1,0.1,0.1,0.1)
		_HitAniValue ("击中动画渐变", Range(0, 1)) = 0
		_FrozenColorValue ("冰冻颜色显示", Range(0, 1)) = 0
		_FrozenSaturation ("冰冻颜色饱和", Range(-10, 10)) = 0.2
		_FrozenColor ("冰冻颜色", Vector) = (0.564,1,1,1)
		_Alpha ("透明度", Float) = 1
		_MainTex ("主贴图(RGB)", 2D) = "White" {}
		_AlphaTex ("Alpha贴图(RA)", 2D) = "White" {}
		_AlphaA_Strength ("Alpha A Strength", Range(0, 2)) = 1
		_AlphaB_Strength ("Alpha B Strength", Range(0, 2)) = 1
		_BumpMap ("法线贴图", 2D) = "Bump" {}
		_Cube ("反射Cubemap", Cube) = "Black" {}
		_NoiseTex ("噪声贴图", 2D) = "White" {}
		_Albedo ("环境光强度", Range(0, 1)) = 0.5
		_Shininess ("亮度", Range(0.01, 3)) = 1.5
		_Gloss ("光泽度", Range(0, 1)) = 0.5
		_Reflection ("反射值", Range(0, 1)) = 0.5
		_FrezFalloff ("高光边缘衰减", Range(0, 10)) = 4
		_FlowStrenth ("流动强度", Float) = 1
		_FlowTime ("流动增量时间", Float) = 0
		_Scale ("阴影缩放", Float) = 1
	}
	//DummyShaderTextExporter
	SubShader{
		Tags { "RenderType"="Opaque" }
		LOD 200

		Pass
		{
			HLSLPROGRAM
			#pragma vertex vert
			#pragma fragment frag

			float4x4 unity_ObjectToWorld;
			float4x4 unity_MatrixVP;
			float4 _MainTex_ST;

			struct Vertex_Stage_Input
			{
				float4 pos : POSITION;
				float2 uv : TEXCOORD0;
			};

			struct Vertex_Stage_Output
			{
				float2 uv : TEXCOORD0;
				float4 pos : SV_POSITION;
			};

			Vertex_Stage_Output vert(Vertex_Stage_Input input)
			{
				Vertex_Stage_Output output;
				output.uv = (input.uv.xy * _MainTex_ST.xy) + _MainTex_ST.zw;
				output.pos = mul(unity_MatrixVP, mul(unity_ObjectToWorld, input.pos));
				return output;
			}

			Texture2D<float4> _MainTex;
			SamplerState sampler_MainTex;
			float4 _Color;

			struct Fragment_Stage_Input
			{
				float2 uv : TEXCOORD0;
			};

			float4 frag(Fragment_Stage_Input input) : SV_TARGET
			{
				return _MainTex.Sample(sampler_MainTex, input.uv.xy) * _Color;
			}

			ENDHLSL
		}
	}
	Fallback "Diffuse"
}