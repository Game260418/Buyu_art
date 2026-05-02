Shader "QuWan/Effect/UniFx_Destabilization" {
	Properties {
		_MainTex ("Texture", 2D) = "white" {}
		[HDR] _MainTexColor ("MainTexColor", Vector) = (1,1,1,1)
		_TexUVRoll ("TexUVRoll (XY:MainTex  ZY:SecondTex)", Vector) = (0,0,0,0)
		_MainTexLight ("MainTexLight", Range(0, 8)) = 1
		_MainTexAlphaPower ("MainTexAlphaPower", Range(0, 10)) = 1
		_MainTexRGBPower ("MainTexRGBPower", Range(0, 10)) = 1
		_MainTexLightAffectAlpha ("MainTexLightAffectAlpha [Toggle]", Float) = 1
		_MainTexRGBDetailLerp ("MainTexRGB DetailLerp", Range(0, 1)) = 0
		_MainCustom ("UseCustom [Toggle]", Float) = 0
		_MainCustomTiling ("Offset/Tiling [Toggle]", Float) = 0
		_MainTexPolarUV ("MainTexPolarUV [Toggle]", Float) = 0
		_MainTexPolarUScale ("MainTexPolarUScale", Range(0, 10)) = 0
		_MainTexPolarUVScale ("MainTexPolarVScale", Range(0, 10)) = 0
		_MainTexFlowmap ("Flowmap", 2D) = "white" {}
		_MainTexFlowmapCustom ("Flowmap Custom", Float) = 0
		_MainTexFlowmapControl ("Flowmap Control", Range(0, 1)) = 1
		_SecondTex ("SecondTex", 2D) = "white" {}
		[HDR] _SecondTexColor ("SecondTexColor", Vector) = (1,1,1,1)
		_SecondTexLight ("SecondTexLight", Range(0, 8)) = 1
		_SecondTexLightAffectAlpha ("SecondTexLightAffectAlpha [Toggle]", Float) = 1
		_SecondCustom ("UseCustom [Toggle]", Float) = 0
		_SecondTexPolarUV ("SecondTexPolarUV [Toggle]", Float) = 0
		_SecondTexPolarUVScale ("SecondTexPolarVScale", Range(0, 10)) = 0
		_SecondTexPolarUScale ("SecondTexPolarUScale", Range(0, 10)) = 0
		_Noise ("Noise", 2D) = "white" {}
		_NoiseMulti ("NoiseMulti", Range(0, 10)) = 0
		_NoiseUVRollUseTime ("NoiseUVRollUseTime  [Toggle]", Float) = 1
		_NoiseUVRoll ("NoiseUVRoll", Vector) = (0,0,0,0)
		_NoisePolarUVScale ("NoisePolarVScale", Range(0, 10)) = 0
		_NoisePolarUScale ("NoisePolarUScale", Range(0, 10)) = 0
		_Mask ("Mask", 2D) = "white" {}
		_MaskUVRoll ("MaskUVRoll", Vector) = (0,0,0,0)
		_MaskIntensity ("MaskIntensity", Range(0, 5)) = 1
		_MaskPolarUV ("MaskPolarUV  [Toggle]", Float) = 0
		_MaskPolarUVCustom ("MaskUVCustom  [Toggle]", Float) = 0
		_MaskPolarUVCustomTiling ("Offset/Tiling  [Toggle]", Float) = 0
		_DissolveMask ("DissolveMask", 2D) = "white" {}
		_DissolveControlTex ("DissolveControl Tex", 2D) = "white" {}
		_DissolveIntensity ("DissolveIntensity", Range(0, 5)) = 1
		_DissolveControl ("DissolveControl", Range(-1, 1)) = 0
		_DissolveCustom ("DissolveCustom  [Toggle]", Float) = 0
		_UseUVScale ("UseUVScale  [Toggle]", Float) = 0
		_DissolveMaskUVScale ("DissolveMaskUVScale", Range(0.01, 2)) = 1
		_UseCircleMask ("UseCircleMask [Toggle]", Float) = 0
		_UseCustom ("UseCustom [Toggle]", Float) = 0
		_CircleMask ("CircleMask", Range(0, 1)) = 0.45
		_rotation ("rotation", Range(0, 6.28)) = 0
		_PolarMaskControl ("PolarMaskControl", Range(-3.14, 5)) = 5
		_PolarMaskSmoothSide ("SmoothSide", Range(1, 4)) = 1
		_PolarMaskDirection ("Direction", Float) = 0
		[HDR] _FresnelColor ("FresnelColor", Vector) = (0,0,0,0)
		_FresnelSideA ("Fresnel_A", Range(-1, 1)) = 0
		_FresnelSideB ("Fresnel_B", Range(-1, 1)) = 1
		_UseNormalSmoke ("UseNormalSmoke [Toggle]", Float) = 0
		_SmokeShadowIntensity ("Shadow Intensity", Range(0, 0.5)) = 0.3
		_MaskForTex2 ("MaskForTex2 [Toggle]", Float) = 0
		_AddMulti ("TextureAdd1&Multi0", Float) = 0
		_AlphaPremulti ("AlphaPremultiplied&Multi0", Float) = 0
		[HideInInspector] _StencilComp ("Stencil Comparison", Float) = 8
		[HideInInspector] _Stencil ("Stencil ID", Float) = 0
		[HideInInspector] _StencilOp ("Stencil Operation", Float) = 0
		[HideInInspector] _StencilWriteMask ("Stencil Write Mask", Float) = 255
		[HideInInspector] _StencilReadMask ("Stencil Read Mask", Float) = 255
		[HideInInspector] _ZWrite0 ("__zwrite", Float) = 0
		[HideInInspector] _Blend ("__blend", Float) = 1
		[HideInInspector] _Ztest ("__ztest", Float) = 4
		[HideInInspector] _Mode ("__mode", Float) = 1
		[HideInInspector] _Foldout ("__foldout", Float) = 0
		[HideInInspector] _Cull ("__cull", Float) = 2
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
	//CustomEditor "UniFxDestabilizationGUI"
}