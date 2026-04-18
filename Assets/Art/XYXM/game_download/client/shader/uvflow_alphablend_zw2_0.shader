Shader "FX/UvFlow_AlphaBlend_zw2" {
	Properties {
		_MainColor ("MainColor", Vector) = (0.5019608,0.5019608,0.5019608,0.5019608)
		_Intensity ("Intensity", Float) = 2
		[NoScaleOffset] _MainTexture ("MainTexture", 2D) = "white" {}
		_TillingUVspeed ("Tilling&UVspeed", Vector) = (1,1,1,1)
		[NoScaleOffset] _TextureMaskR ("Texture Mask(R)", 2D) = "white" {}
		_TexMask_TillingUVspeed ("TexMask_Tilling&UVspeed", Vector) = (1,1,1,1)
		[Toggle] _MaskSwitchRA ("MaskSwitch(R/A)", Float) = 0
		[HideInInspector] _texcoord ("", 2D) = "white" {}
		[HideInInspector] __dirty ("", Float) = 1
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
	Fallback "Diffuse"
}