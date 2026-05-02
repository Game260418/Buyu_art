Shader "BokeGame/PBR_Crystal" {
	Properties {
		_TintColor ("TintColor", Vector) = (1,1,1,1)
		_MainTex ("RGB=BaseTex,A=Emission", 2D) = "white" {}
		_NormalTex ("法线贴图", 2D) = "bump" {}
		_MetalSmoothTex ("R粗糙度,G内发光遮罩,B=AO", 2D) = "white" {}
		[Header(Rough Metal Control)] _AOIntensity ("AO强度", Range(0, 1)) = 1
		_Roughness ("粗糙度加减", Range(-1, 1)) = 0
		[Header(Refract)] _DetailMap ("内部杂质贴图", 2D) = "white" {}
		_DetailDepth ("杂质深度", Float) = 25
		_DetailBrightness ("杂质亮度", Float) = 2
		_DetailRimMin ("杂质可见度Min", Range(-1, 1)) = 0.3
		_DetailRimMax ("杂质可见度Max", Range(-1, 1)) = 1
		_RefractionUV ("背景折射程度", Float) = 10
		_RefractOpacity ("背景可见度", Range(0, 1)) = 0.05
		[Header(Reflection)] _IndirColor ("宝石反射颜色", Vector) = (1,1,1,1)
		_Reflectivity ("反射率倍率", Range(0, 20)) = 12
		_IndirCubeMap ("环境反射Cube", Cube) = "black" {}
		_RotateAngle ("环境图旋转", Float) = 0
		_EnvExposure ("环境反射强度", Range(0, 10)) = 1
		[Header(Light Control)] _DirLightExposure ("平行光亮度", Range(0, 10)) = 1
		_PunctualLightSpecularExposure ("高光亮度", Range(0, 10)) = 1
		[HDR] _EmissionCol ("自发光颜色", Vector) = (0.448,0.591,0.662,0)
		_EmissionExposure ("自发光亮度", Float) = 0
		[Header(AmbLight)] _AmbientLightDir ("补光方向", Vector) = (-50,100,-100,0)
		_AmbientLightColor ("补光颜色", Vector) = (1,1,1,0)
		_AmbientLightIntensity ("补光亮度", Float) = 5
		[Header(InnerLight)] _InnerLightPos ("内发光位置(相对于模型中心)", Vector) = (0,0,0,0)
		_InnerLightColor ("内发光颜色", Vector) = (1,1,1,0)
		_InnerLightRange ("内发光衰减范围", Float) = 2
		_InnerDistortion ("内发光折射", Range(0, 1)) = 0.8
		_InnerPower ("内发光Power", Float) = 1
		_InnerLightScale ("内发光亮度", Float) = 30
		[Header(RimLight)] _RimColor ("边缘光颜色", Vector) = (1,1,1,0)
		_RimIntensity ("边缘光亮度", Float) = 5
		_RimMin ("边缘光范围Min", Range(-1, 1)) = 0
		_RimMax ("边缘光范围Max", Range(-1, 1)) = 1
		[HideInInspector] _AlphaClip ("Clip强度", Range(0, 1)) = 1
		[HDR] _OverlayColor ("叠加的颜色（做受击效果的）", Vector) = (0,0,0,0)
		[Space(50)] [Header(Frozen)] [Toggle(_FROZEN_ENABLE)] _FrozenEnable ("Frozen Enable", Float) = 0
		[LightDir] _FrozenLight ("Frozen Light", Vector) = (1,1,1,1)
		_FrozenTexture ("Frozen Texture", 2D) = "white" {}
		[HDR] _FrozenColor ("Frozen Diffuse Color", Vector) = (1,1,1,1)
		[Toggle] _ObejectUVSwitch ("物体空间UV开关", Float) = 0
		_FrozenDiffuseIntensity ("Frozen Diffuse Intensity", Range(0, 1)) = 0.2
		_FrozenDiffuseUpColor ("Frozen Diffuse Up Color", Vector) = (0.72,0.9,1,1)
		_FrozenDiffuseSideColor ("Frozen Diffuse Side Color", Vector) = (0,0.28,0.46,1)
		_FrozenDiffuseDownColor ("Frozen Diffuse Down Color", Vector) = (0.25,0.25,0.25,1)
		_FrozenSpecularMap ("Frozen Specular Map", 2D) = "white" {}
		_FrozenSpecularPow ("Frozen Specular Pow", Range(0.1, 10)) = 5
		_FrozenCubeMap ("Frozen Cube Map", Cube) = "black" {}
		_FrozenCubeMipmapLevel ("Frozen Cube MipmapLevel", Range(0, 7)) = 1
		[HDR] _FrozenCubeColor ("Frozen Cube Color", Vector) = (1,1,1,1)
		_FrozenCubeIndensity ("Frozen Indensity", Range(0, 5)) = 1.3
		_FrozenAlpha ("Frozen Alpha", Range(0, 1)) = 1
		_FrozenDisortion ("Frozen Disortion", Range(0, 1)) = 0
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
	Fallback "Hidden/Universal Render Pipeline/FallbackError"
}