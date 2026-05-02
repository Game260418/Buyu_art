Shader "PBR_YU" {
	Properties {
		[Toggle(_USEUNITYINDIRSPECULAR_ON)] _UseUnityIndirSpecular ("是否使用unity内置的cubemap", Float) = 1
		_TintColor ("baseColr", Vector) = (1,1,1,1)
		_MainTex ("RGB=BaseTex,A=Emission", 2D) = "white" {}
		_NormalTex ("法线贴图", 2D) = "bump" {}
		_MetalSmoothTex ("R粗糙度,G金属度,B=AO,A=SSS", 2D) = "white" {}
		[Header(Rough Metal Control)] _AOIntensity ("AO强度", Range(0, 1)) = 1
		_Metalness ("金属度", Range(0, 1)) = 1
		_Roughness ("粗糙度", Range(0, 1)) = 1
		[Header(Light Control)] _DirLightColor ("平行光颜色", Vector) = (1,1,1,0)
		_SpecularColor ("高光颜色", Vector) = (1,1,1,0)
		_DirLightExposure ("平行光亮度", Range(0, 10)) = 0.8
		_EnvExposure ("环境光强度", Range(0, 10)) = 0.96
		_SHExposure ("SH亮度(烘焙lightmap后失效)", Range(0, 10)) = 0.53
		[HideInInspector] _LightMapExposure ("LightMap亮度", Range(0, 10)) = 1
		[Header(IndirSpecular)] _IndirCubeMap ("IndirCubeMap", Cube) = "black" {}
		_IndirIntensity ("IndirIntensity", Range(0, 1)) = 1
		_RotateAngle ("RotateAngle", Float) = 0
		_IndirColor ("IndirColor", Vector) = (1,1,1,1)
		[Header(SSS Control)] [HideInInspector] _SkinSSSfresnelMask ("皮肤菲尼尔", Range(0, 1)) = 0.128
		[HideInInspector] _SkinSSSTransmission ("SSS强度", Range(0, 1)) = 0.866
		[HideInInspector] _SkinSSSScatterColor ("SSS颜色", Vector) = (1,0.3161765,0.3161765,0)
		[Header(Shadow Control)] _ShadowDarkness ("阴影深浅", Range(0, 1)) = 0
		_ShadowCol ("阴影颜色", Vector) = (0,0,0,0)
		[Header(Advanced Control (Ask TA About This))] _PunctualLightSpecularExposure ("高光亮度", Range(0, 10)) = 1
		_PointLightExposure ("点光高光亮度", Range(0, 10)) = 1
		_CosMin ("暗部曝光", Range(0.01, 0.95)) = 0.01
		_envBDRFFactor ("高光色泽度", Range(-1, 1)) = 0.58
		[Header(TransLight)] _TransLightColor ("透光颜色", Vector) = (1,1,1,0)
		_TransDistortion ("透光 Distortion", Range(0, 1)) = 0.2
		_TransPower ("透光 Power", Float) = 1
		_TransLightScale ("透光 Scale", Float) = 2
		[Space(50)] [Header(Frozen)] [Toggle(_FROZEN_ENABLE)] _FrozenEnable ("Frozen Enable", Float) = 0
		[LightDir] _FrozenLight ("Frozen Light", Vector) = (1,1,1,1)
		_FrozenTexture ("Frozen Texture", 2D) = "white" {}
		[Toggle] _ObejectUVSwitch ("物体空间UV开关", Float) = 0
		[HDR] _FrozenColor ("Frozen Diffuse Color", Vector) = (1,1,1,1)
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