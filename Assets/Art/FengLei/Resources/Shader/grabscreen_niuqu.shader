Shader "Boke/GrabScreen_NiuQu" {
	Properties {
		_BumpTex ("Normalmap (RG) & Alpha (A)", 2D) = "black" {}
		_BumpAmt ("Distortion(扭曲强度)", Range(0, 1)) = 0.3
		_speed_x ("speed_x", Float) = 0
		_speed_y ("speed_y", Float) = 0
		[Toggle(_SWITCH_CUSTOM1_XY_ON)] _Switch_Custom1_xy ("开启CusTom控制", Float) = 0
		[Toggle(_USE_MASKTEXTURE)] _MaskTextureEnable ("Mask Texture Enable", Float) = 0
		_MaskTex ("Mask Texture", 2D) = "white" {}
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