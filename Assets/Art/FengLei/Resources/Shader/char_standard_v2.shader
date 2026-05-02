Shader "Char/Standard_v2" {
	Properties {
		_BloomClamp ("Bloom Clamp", Float) = 65472
		_TintColor ("baseColr", Vector) = (1,1,1,1)
		_MainTex ("RGB=BaseTex,A=Emission", 2D) = "white" {}
		[Toggle(_AlphaIgnoreMetallic)] _AlphaIgnoreMetallicEnable ("Alpha Ignore Metallic", Float) = 0
		_MainTexMipmapBias ("Main Tex Mipmap Bias", Range(0, -2)) = 0
		_NormalTex ("法线贴图", 2D) = "bump" {}
		_NormalScale ("Normal Scale", Range(0, 2)) = 1
		_CompMask ("R粗糙度,G金属度,B=AO,A=Dissolve", 2D) = "white" {}
		[Toggle(_ALPHATEST_ON)] _AlphaTestEnable ("Alpha Test Enable ", Float) = 0
		_AlphaThrehold ("Alpha Threhold", Range(-0.1, 1)) = 0
		[Header(Rough Metal Control)] [Space(10)] _MetalicRemapMin ("Metalic Remap Min", Float) = 0
		_MetalicRemapMax ("Metalic Remap Max", Float) = 1
		_RoughnessRemapMin ("Roughness Remap Min", Float) = 0
		_RoughnessRemapMax ("Roughness Remap Max", Float) = 1
		_MetallicScale ("Metallic Scale", Range(0, 1)) = 1
		_RoughnessScale ("Roughness Scale", Range(0, 1)) = 1
		[Toggle] _UseCompAO ("Use Comp AO", Float) = 0
		_AOScale ("AO Scale", Range(0, 1)) = 1
		[HDR] _SpecularColor ("高光颜色", Vector) = (1,1,1,0)
		_Brightness ("Brightness", Range(0, 5)) = 1
		_Saturation1 ("Saturation", Range(0, 5)) = 1
		_Contrast ("Contrast", Range(0, 5)) = 1
		_HalfLambertFactor ("Half Lanbert Factor", Range(0, 1)) = 0
		[Header(Custom Light)] [Space(10)] [Toggle] _CUSTOMLIGHT_ON ("使用Shader内置光", Float) = 0
		[LightDir] _CustomMainLightDir ("Custom MainLight Dir", Vector) = (0.98,0.19,0,1)
		_CustomMainLightColor ("内置主光颜色", Vector) = (1,1,1,0)
		_CustomMainLightIntensity ("内置主光亮度", Float) = 1
		[Space(5)] [Toggle(_CUSTOMLIGHT_ADD)] _CUSTOMLIGHT_ADD ("添加附加内置光", Float) = 0
		[LightDir] _CustomAddLightDir ("Custom SecondLight Dir", Vector) = (0,0,-1,1)
		_CustomAddLightColor ("附加内置光颜色", Vector) = (1,1,1,0)
		_CustomAddLightIntensity ("附加内置光亮度", Float) = 1
		_MetalCompensate ("Metal Compensate", Range(0, 2)) = 0
		[Header(Custom Cubemap)] [Space(10)] [Toggle(_USEINDIRSPECULAR_ON)] _UseIndirSpecular ("是否使用自定义反射", Float) = 0
		_IndirCubeMap ("反射图Cubemap", Cube) = "black" {}
		[Toggle] _IgnoreRoughness ("Ignore Roughness ", Float) = 0
		_MipmapLevel ("Mipmap Level", Range(0, 7)) = 0
		_RotateAngleX ("反射图旋转 X", Range(0, 360)) = 0
		_RotateAngleY ("反射图旋转 Y", Range(0, 360)) = 0
		_RotateSpeedX ("Rotate Speed X", Float) = 0
		_RotateSpeedY ("Rotate Speed Y", Float) = 0
		_IndirPow ("反射图cubemap Pow", Range(0.01, 5)) = 1
		[HDR] _IndirColor ("反射颜色", Vector) = (1,1,1,1)
		_IndirRadius ("反射图cubemap 扩散半径", Range(0, 2)) = 0
		[Toggle] _DirectionalFresnel ("Directional Fresnel", Float) = 1
		_FresnelThreshold ("Fresnel Threshold", Range(0, 1)) = 0.5
		_FresnelSmooth ("Fresnel Smooth", Range(0, 0.5)) = 0.5
		_FresnelIntensity ("Fresnel Intensity", Float) = 1
		_NometalReflProbeIntensity ("Nometal Reflection Intensity", Range(0, 5)) = 1
		_MetalReflProbeIntensity ("Metal Reflection Intensity", Range(0, 5)) = 1
		[Toggle(_CAMERA_FOV)] _EnablePersp ("Enable Persp", Float) = 0
		_CameraFOV ("Camera FOV", Float) = 126.81
		[Header(Matcap)] [Space(10)] [Toggle(_MATCAP_ON)] _MatcapEnable ("Matcap Enable", Float) = 0
		_MatcapTexture ("Matcap Texture", 2D) = "black" {}
		_MatcapMaskTexture ("Matcap Mask Texture", 2D) = "white" {}
		_MatcapScale ("Matcap Scale", Range(0, 5)) = 1
		_MatcapColor ("Matcap Color", Vector) = (1,1,1,1)
		_MatcapRotation ("Matcap Rotation", Range(0, 360)) = 0
		_MatcapPow ("Matcap Pow", Range(0, 5)) = 1
		_MedColor ("Med Tone Color", Vector) = (1,1,1,1)
		_MedThreshold ("Med Tone Threshold", Range(0, 1)) = 1
		_MedSmooth ("Med Tone Smooth", Range(0, 0.5)) = 0.25
		[Space(10)] _DarkColor ("Dark Color", Vector) = (1,1,1,1)
		_DarkThreshold ("Dark Threshold", Range(0, 1)) = 0.5
		_DarkSmooth ("Dark Smooth", Range(0, 0.5)) = 0.25
		[Space(10)] _ReflectColor ("Reflect Color", Vector) = (0,0,0,0)
		_ReflectThreshold ("Reflect Threshold", Range(0, 1)) = 0
		_ReflectSmooth ("Reflect Smooth", Range(0, 0.5)) = 0.25
		[Header(Emiss)] [Space(10)] _EmissionChannel ("自发光模式", Float) = 0
		_EmissionTex ("Emission Texture", 2D) = "black" {}
		_EmissionBlend ("自发光混合BaseColor", Range(0, 1)) = 0
		[HDR] _EmissionCol ("自发光颜色", Vector) = (0.448,0.591,0.662,0)
		_EmissionExposure ("自发光亮度", Range(0, 10)) = 1
		[Header(Rim)] [Space(10)] [Toggle(_RIM_ON)] _RIM_ON ("_RIM_ON", Float) = 0
		[HDR] _RimColor ("Rim Color", Vector) = (0,0,0,0)
		_RimRange ("Rim Range", Range(0, 10)) = 1
		_RimHardness ("Rim Hardness", Range(0, 5)) = 1
		_RimViewDirOffsetXYZ ("Rim ViewDir Offset (XYZ)", Vector) = (0,0,0,0)
		[Toggle] _RimMultiSelfColor ("Rim Multi Self Color", Float) = 0
		[Toggle] _VertexFragNormalSwitch ("Vertex Frag Normal Switch", Float) = 0
		_RealAlpha ("Real Alpha", Range(0, 1)) = 1
		[Toggle(DISSOLVE_ON)] _DISSOLVE_ON ("_DISSOLVE_ON", Float) = 0
		_DissolveTex ("溶解贴图", 2D) = "white" {}
		_DissAmount ("_DissAmount", Range(0, 1)) = 0
		_DissolveSpread ("溶解扩散值", Range(0.001, 1)) = 0.11
		_EdgeColor ("溶解边缘颜色", Vector) = (0.5019608,0.5019608,0.5019608,0)
		_EdgeWidth ("溶解边缘宽度", Range(0.001, 2)) = 0.5
		_EdgeIntensity ("溶解颜色强度", Float) = 10
		[Toggle] _UseLocalPosDissolve ("Use Local Position Dissolve", Float) = 0
		_LocalPositionRange ("Local Pos Range", Float) = 0
		_LocalPosDir ("Local Pos Dir", Vector) = (0,1,0,0)
		[HideInInspector] _AlphaClip ("Clip强度", Range(0, 1)) = 1
		[Space(10)] [Header(Hit)] [HDR] _OverlayColor ("叠加的颜色（做受击效果的）", Vector) = (1,0,0,0)
		[Toggle(_Hit_RIM)] _Hit_RIM ("开启自定义内发光受击效果", Float) = 0
		_HitRimRange ("Hit Rim Range", Range(0, 2)) = 1
		_HitRimHardness ("Hit Rim Hardness", Range(0.001, 30)) = 7
		_HitRimDirection ("Hit Rim Direction", Vector) = (0,0,0,0)
		[Toggle(_FROZEN_ENABLE)] _FrozenEnable ("Frozen Enable", Float) = 0
		[LightDir] _FrozenLight ("Frozen Light", Vector) = (1,1,1,1)
		[Toggle] _ObejectUVSwitch ("ObjectUV Switch", Float) = 0
		_FrozenTexture ("Frozen Texture", 2D) = "white" {}
		[HDR] _FrozenColor ("Frozen Diffuse Color", Vector) = (1,1,1,1)
		_FrozenNormalMap ("Frozen Normal Map", 2D) = "bump" {}
		_FrozenNormalMapScale ("Frozen Normal Map Scale", Range(0, 2)) = 1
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
		[Toggle(_IRIDESCENCE_ON)] _Iridescence_On ("开启虹彩效果", Float) = 0
		_Iridescence ("虹彩强度", Range(0, 1)) = 1
		_IridescenceThickness ("虹彩颜色", Range(0, 1)) = 1
		[Toggle] _Iridescence_Enhance_On ("虹彩增强", Float) = 0
		_IridescenceEnhance ("虹彩增强程度", Range(0, 1)) = 1
		_IridescenceThickness2 ("虹彩增强颜色", Range(0, 1)) = 1
		[Toggle(_CLEARCOAT_ENABLE)] _ClearcoatEnable ("Clear Coat Enable", Float) = 0
		_ClearcoatThreshold ("Clear Coat Threshold", Range(0, 1)) = 0
		_ClearcoatSmooth ("Clear Coat Smooth", Range(0, 0.5)) = 0.25
		_ClearcoatCubemap ("Clear Coat Cubemap", Cube) = "skybox" {}
		_ClearcoatMipmapLevel ("Clear Coat Mipmap Level", Range(0, 7)) = 0
		_ClearcoatIntensity ("Clear Coat Intensity", Float) = 1
		_ClearcoatSaturation ("Clear Coat Saturation", Range(0, 2)) = 1
		_ClearcoatContrast ("Clear Coat Contrast", Range(0, 2)) = 1
		_FalloffColor ("Falloff Color", Vector) = (1,1,1,1)
		_FalloffFactor ("Falloff Factor", Range(0, 1)) = 0.5
		_SparkTexture ("Spark Texture", 2D) = "black" {}
		_SparkDensity ("Spark Density", Float) = 20
		_SparkRange ("Spark Range", Range(0, 1)) = 0.5
		_SparkIntensity ("Spark Intensity", Float) = 1
		[Toggle(_SSS_ON)] _SSSEnable ("SSS Enable", Float) = 0
		_ThicknessMap ("Thickness Map", 2D) = "white" {}
		_SSSColor ("SSS Color", Vector) = (1,1,1,1)
		_SSSStrength ("SSS Strength", Float) = 1
		_ThicknessMin ("Thickness Min", Float) = 0
		_ThicknessMax ("Thickness Max", Float) = 1
		_SecondLobeWeight ("Second Lobe Weight", Range(0, 2)) = 0.5
		[Toggle] _ACES_Enable ("ACES Enable", Float) = 0
		[Toggle] _FixSubstancePainter ("Fix Substance Painter", Float) = 0
		_FixSaturation ("Fix Final Saturation", Range(0, 2)) = 1
		_FixContrast ("Fix Contrast", Range(0, 2)) = 1.05
		_FixBrightness ("Fix Brightness", Range(0, 2)) = 1.05
		[Toggle] _SelfShadowSwitch ("Self Shadow Switch", Float) = 0
		_Mode ("Blend Mode", Float) = 0
		[HideInInspector] _QueueOffset ("Queue Offset", Float) = 0
		[HideInInspector] _SrcBlend ("SrcAlpha Blend", Float) = 0
		[HideInInspector] _DstBlend ("DstAlpha Blend", Float) = 1
		[Enum(UnityEngine.Rendering.CullMode)] _CullMode ("Cull Mode", Float) = 2
		[Enum(Off,0,On,1)] [HideInInspector] _ZWrite ("ZWrite Mode", Float) = 1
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
	//CustomEditor "CharactorShaderV2GUI"
}