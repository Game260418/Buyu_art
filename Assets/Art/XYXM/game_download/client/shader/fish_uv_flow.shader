Shader "Fish/UV_Flow" {
	Properties {
		_Texture0 ("Texture 0", 2D) = "white" {}
		_R_ColoR ("R_ColoR", Vector) = (0.5019608,0.5019608,0.5019608,0.5)
		_R_Intensity ("R_Intensity", Float) = 1
		_Flow_Colpr ("Flow_Colpr", Vector) = (0.5019608,0.5019608,0.5019608,0.5)
		_Rate ("Rate", Float) = 2
		_G_UV_Tiling ("G_UV_Tiling", Vector) = (1,1,0,0)
		_G_Uv_SpeeD ("G_Uv_SpeeD", Vector) = (1,0,0,0)
		_Flow_Intensity ("Flow_Intensity", Float) = 1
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
}