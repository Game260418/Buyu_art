Shader "Effect/Particles/FX_RimLihgt" {
	Properties {
		[HDR] _RimLihgtColor ("RimLihgt Tex Color", Vector) = (1,1,1,1)
		_RimLihgtMap ("RimLihgt Tex (RGB)", 2D) = "white" {}
		[HDR] _RimLihgtTint ("RimLihgt Tint", Vector) = (0,0,0,1)
		_RimLihgtSpeedU ("RimLihgt Speed U", Float) = 0
		_RimLihgtSpeedV ("RimLihgt Speed V", Float) = 0
		_RimLihgtPower ("RimLihgt Power", Range(1E-05, 10)) = 3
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