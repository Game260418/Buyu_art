Shader "Custom/Fish/FishWaveLightTwoPassWithNormal" {
	Properties {
		_MainTex ("Base (RGB)", 2D) = "white" {}
		_MainMaskTex ("MainMaskTex", 2D) = "white" {}
		_Normals ("Normals", 2D) = "bump" {}
		_WaveTex ("Wave Texture", 2D) = "black" {}
		_WaveMaskTex ("Wave Mask Texture", 2D) = "white" {}
		_WaveColor ("WaveColor", Vector) = (1,1,1,1)
		_WaveAlpha ("WaveAlpha", Range(0, 1)) = 0.75
		_WaveRange ("WaveRange", Range(2, 5)) = 2
		_AmbientColor ("AmbientColor", Vector) = (0,0,0,0)
		_LightColor ("LightColor", Vector) = (1,1,1,1)
		_LightDensity ("LightDensity", Range(0, 2)) = 1
		_SpecCor ("SpecColor", Vector) = (1,1,1,1)
		_Specular ("Specular", Range(10, 500)) = 10
		_Light_Dir_X ("Light_Dir_X", Range(-1, 1)) = 0
		_Light_Dir_Y ("Light_Dir_Y", Range(-1, 1)) = 1
		_Light_Dir_Z ("Light_Dir_Z", Range(-1, 1)) = 0
		_Test ("Test", Float) = 0
		_DarkCor ("DarkCor", Vector) = (0,0,0,0)
		_DarkCorRange ("DarkCorRange", Range(2, 10)) = 2
		[Toggle(_CLIP_HIDE)] _CLIP_HIDE ("开启Clip渐隐", Float) = 0
		_AlphaClip ("Clip强度", Range(0, 1)) = 1
		_OverlayColor ("OverlayColor", Vector) = (0,0,0,0)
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
	Fallback "Diffuse"
}