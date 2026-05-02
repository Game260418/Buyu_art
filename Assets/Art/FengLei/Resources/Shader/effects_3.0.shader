Shader "Effect/Particles/Effects_3.0" {
	Properties {
		[HideInInspector] _YTOriBlend ("Ori Blend Pattern", Float) = 5
		_YTCisBlend ("Blend Pattern", Float) = 10
		_YTECull ("Cull Pattern", Float) = 2
		[Toggle(_MAINTEX_CLAMP_FLOW)] _TextureFlow ("Texture Flow CustomData.xy", Float) = 0
		_Texture ("Texture", 2D) = "white" {}
		_BlendNormalAdd ("Blend Normal Add", Range(0, 1)) = 0
		_TexRotation ("Tex Rotation", Range(0, 360)) = 0
		[HDR] _MainColor ("Main Color", Vector) = (1,1,1,1)
		_Tex_UV ("Tex_UV", Vector) = (0,0,0,0)
		[Space] [Space] [Space] [Space] [Toggle(SECOND_TEXTURE_ACTIVE)] _SecTexActive ("SecondTex Active", Float) = 0
		_SecTex ("Second Texture", 2D) = "white" {}
		_SecTex_UV ("Second UV", Vector) = (0,0,1,1)
		_SecTex_Rotation ("Second Tex Rotation", Range(0, 360)) = 0
		[Space] [Space] [Toggle(NQ_PATTERN_ACTIVE)] _NiuQu ("NiuQu Pattern Active", Float) = 0
		_NQX_Tex ("NiuQuX_Tex", 2D) = "white" {}
		_NQX_Tex_UV ("NiuQuX_Tex_UV", Vector) = (0,0,0,0)
		_NQX_Intensity ("NiuQuX_Intensity", Range(0, 1)) = 0
		[MaterialToggle] _NQX_Lerp ("NQX_Lerp", Float) = 1
		[MaterialToggle] _NQX_Weight ("NQX_Weight", Float) = 0
		[Space] [Space] [Toggle(RJ_PATTERN_ACTIVE)] _Dissolve ("Dissolve Active", Float) = 0
		[Toggle(_DISSOLVE_ANIM)] _DissolveCustomData ("Dissolve CustomData2.x", Float) = 0
		_RJY_MaskTex ("RJY_MaskTex", 2D) = "white" {}
		_RJY_Tex_UV ("RJY_Tex_UV", Vector) = (0,0,0,0)
		_RJY_Intensity ("RJY_Intensity", Range(-1, 1)) = 0
		_RJY_Edge ("Rongjie_bianyuan", Range(0, 1)) = 0
		_RJY_LineWidth ("RJY_LineWidth", Range(0, 1)) = 0
		[HDR] _RJY_FirstColor ("RJY_Edge_FirstColor", Vector) = (0,0,0,0)
		[HDR] _RJY_SecondColor ("RJY_Edge_SecondColor", Vector) = (0,0,0,0)
		[Space] [Space] [Toggle(MASK_PATTERN_ACTIVE)] _MaskActive ("Mask Active", Float) = 0
		[Toggle(_MASKTEX_CLAMP_FLOW)] _MaskTexFlow ("MaskTex Flow CustomData.zw", Float) = 0
		_MaskTexture ("MaskTex", 2D) = "white" {}
		[MaterialToggle] _Mask_Lerp ("Mask_Lerp", Float) = 0
		[Enum(Mask R, 0, Mask A, 1)] _Mask_C ("Mask Channel", Float) = 0
		_Mask_A ("Mask Alpha", Range(1, 100)) = 1
		_Mask_Rotation ("Mask Rotation", Range(0, 360)) = 0
		_Mask_FlowX ("MaskTex Flow U", Float) = 0
		_Mask_FlowY ("MaskTex Flow V", Float) = 0
		[HideInInspector] _SelfGrayEffect ("Self Gray Effect", Float) = 0
		_Stencil ("Stencil ID", Float) = 0
		_StencilOp ("Stencil Operation", Float) = 0
		_StencilComp ("Stencil Comparison", Float) = 8
		_StencilReadMask ("Stencil Read Mask", Float) = 255
		_StencilWriteMask ("Stencil Write Mask", Float) = 255
		[Toggle(_BILLBOARD)] _BillboardActive ("Billboard Active", Float) = 0
		_VerticalBillboarding ("Vertical Billboard Restraints", Range(0, 1)) = 1
		[HDR] _FresnelColor ("FresnelColor", Vector) = (0,0,0,1)
		_FresnelSideA ("Fresnel_A", Range(-1, 1)) = 0
		_FresnelSideB ("Fresnel_B", Range(-1, 1)) = 1
		_FresnelMap ("Fresnel Tex (RGB)", 2D) = "white" {}
		_FresnelSpeedU ("Fresnel Speed U", Float) = 0
		_FresnelSpeedV ("Fresnel Speed V", Float) = 0
		_CoordsTiling ("Coords Tiling", Vector) = (1,1,1,1)
		_CoordsOffset ("Coords Offset", Vector) = (0,0,0,0)
		_Coords ("Coords", Float) = 0
		[HideInInspector] _Mode ("__mode", Float) = 1
		[HideInInspector] _Foldout ("__foldout", Float) = 0
		_ZTest ("__ZTest", Float) = 4
		_UseVCol ("Use Vertex Color", Float) = 0
	}
	//DummyShaderTextExporter
	SubShader{
		Tags { "RenderType" = "Opaque" }
		LOD 200

		Pass
		{
			HLSLPROGRAM
			#pragma vertex vert
			#pragma fragment frag

			float4x4 unity_ObjectToWorld;
			float4x4 unity_MatrixVP;

			struct Vertex_Stage_Input
			{
				float4 pos : POSITION;
			};

			struct Vertex_Stage_Output
			{
				float4 pos : SV_POSITION;
			};

			Vertex_Stage_Output vert(Vertex_Stage_Input input)
			{
				Vertex_Stage_Output output;
				output.pos = mul(unity_MatrixVP, mul(unity_ObjectToWorld, input.pos));
				return output;
			}

			float4 frag(Vertex_Stage_Output input) : SV_TARGET
			{
				return float4(1.0, 1.0, 1.0, 1.0); // RGBA
			}

			ENDHLSL
		}
	}
	//CustomEditor "UniFxEffect30GUI"
}