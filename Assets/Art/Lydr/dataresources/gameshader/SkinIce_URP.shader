Shader "SkinIce_URP" {
	Properties {
		[Header(Main and Grabpass)] _MainTex ("Main Map (RGB)", 2D) = "white" {}
		[Toggle(_VERTEXOFFSETNOISE_ON)] _VertexOffsetNoise ("VertexOffsetNoise", Float) = 0
		_VertexOffsetIntensity ("_VertexOffsetIntensity", Range(0, 200)) = 44.6
		[Header(Parallax)] _Parallax ("Parallax", Range(0, 0.5)) = 0.329
		_HeightMap ("Height Map(R) Cilp Map(R) Parallax Map(R)", 2D) = "white" {}
		[Normal] _Normal ("Normal Map", 2D) = "bump" {}
		[Header(Texture)] _Tint ("Main Map Color", Vector) = (1,1,0,1)
		_ColorTop ("Top Col", Vector) = (0,1,1,1)
		_ColorBottom ("Bottom Col", Vector) = (0,1,0,1)
		_GradientOffset ("GradientOffset", Range(-1, 1)) = 0.35
		_Scale ("Main Texture Scale", Range(0, 10)) = 4.58
		_Brightness ("Main Map Color Brigthness", Range(0, 5)) = 0.62
		[Header(Spec and Rim)] _SpecSize ("Specular Size", Range(0.2, 3)) = 0.488
		_RimPower ("Rimpower", Range(0, 5)) = 2.1
		_SoftRimColor ("SoftRim Color", Vector) = (0,0,0,1)
		_HardRimColor ("HardRim Color", Vector) = (0,0,0,1)
		_ClipOffset ("ClipOffset", Range(0, 1)) = 0
		_GradientMaskMap ("GradientMaskMap", 2D) = "white" {}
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

			struct Fragment_Stage_Input
			{
				float2 uv : TEXCOORD0;
			};

			float4 frag(Fragment_Stage_Input input) : SV_TARGET
			{
				return _MainTex.Sample(sampler_MainTex, input.uv.xy);
			}

			ENDHLSL
		}
	}
}