Shader "BokeGame/URP_StandardPBR" {
	Properties {
		_TintColor ("baseColr", Vector) = (1,1,1,1)
		_MainTex ("RGB=BaseTex,A=Emission", 2D) = "white" {}
		_NormalTex ("法线贴图", 2D) = "bump" {}
		_MetalSmoothTex ("R粗糙度,G金属度,B=AO,A=Rim", 2D) = "white" {}
		[Toggle(_COLORADJUST)] _COLORADJUST ("是否调色BaseMap", Float) = 0
		_Brightness ("Brightness", Range(0, 5)) = 1
		_Saturation1 ("Saturation", Range(0, 5)) = 1
		_Contrast ("Contrast", Range(0, 5)) = 1
		[Header(Rough Metal Control)] _OcclusionAdd ("Occlusion Add", Range(-1, 1)) = 0
		_MetalnessAdd ("Metalness Add", Range(-1, 1)) = 0
		_RoughnessAdd ("Roughness Add", Range(-1, 1)) = 0
		_SpecularColor ("高光颜色", Vector) = (1,1,1,0)
		_SpecularNonMetal ("Specular 非金属", Float) = 1
		_SpecularMetal ("Specular 金属", Float) = 1
		[Header(IndirSpecular)] [Toggle(_IBLTONEMAPPING_ON)] _IBLToneMapping ("是否对反射进行Tonemapping", Float) = 0
		_RotateAngle ("环境光旋转", Float) = 0
		[Toggle(_USEINDIRSPECULAR_ON)] _UseIndirSpecular ("是否使用自定义cubemap", Float) = 0
		_IndirCubeMap ("IndirCubeMap", Cube) = "black" {}
		_IndirIntensity ("IndirIntensity", Range(0, 5)) = 1
		_IndirColor ("IndirColor", Vector) = (1,1,1,1)
		_SHExposure ("IndirDiffuse", Range(0, 5)) = 1
		[Header(SSS Control)] _SkinSSSTransmission ("SSS强度", Range(0, 1)) = 0.866
		_SkinSSSScatterColor ("SSS颜色", Vector) = (1,0.3161765,0.3161765,0)
		[Header(Shadow Control)] _ShadowDarkness ("阴影深浅", Range(0, 1)) = 0
		_ShadowCol ("阴影颜色", Vector) = (0,0,0,0)
		[Toggle(_EMISSCOLOR_ON)] _EMISSCOLOR_ON ("自发光混合BaseColor", Float) = 0
		[HDR] _EmissionCol ("自发光颜色", Vector) = (0.448,0.591,0.662,0)
		_EmissionExposure ("自发光亮度", Float) = 1
		[Header(Rim)] [Toggle(_RIM_ON)] _RIM_ON ("_RIM_ON", Float) = 0
		[HDR] _RimColor ("Rim Color", Vector) = (0,0,0,0)
		_RimRange ("Rim Range", Range(0, 2)) = 1
		_RimHardness ("Rim Hardness", Range(0.001, 10)) = 7
		_RimViewDirOffsetXYZ ("Rim ViewDir Offset (XYZ)", Vector) = (0,0,0,0)
		[Header(Dissolve)] [Toggle(_DISSOLVE_ON)] _DISSOLVE_ON ("_DISSOLVE_ON", Float) = 0
		_DissolveTex ("溶解贴图", 2D) = "white" {}
		_DissAmount ("_DissAmount", Range(0, 1)) = 0
		_DissolveSpread ("溶解扩散值", Range(0.001, 1)) = 0.11
		_EdgeColor ("溶解边缘颜色", Vector) = (0.5019608,0.5019608,0.5019608,0)
		_EdgeWidth ("溶解边缘宽度", Range(0.001, 2)) = 0.5
		_EdgeIntensity ("溶解颜色强度", Float) = 10
		[Toggle(_CLIP_HIDE)] _CLIP_HIDE ("开启Clip渐隐", Float) = 0
		_AlphaClip ("Clip强度", Range(0, 1)) = 1
		[HideInInspector] _OverlayColor ("叠加的颜色（做受击效果的）", Vector) = (0,0,0,0)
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