Shader "BokeGame/Glass_Out" {
	Properties {
		_MatCapMap ("MatCapMap", 2D) = "white" {}
		_RefractionMap ("RefractionMap", 2D) = "white" {}
		_RefractionColor ("RefractionColor", Vector) = (0,0,0,0)
		_RefractionIntensity ("RefractionIntensity", Float) = 0
		_Min ("Min", Float) = 0
		_Max ("Max", Float) = 0
		_ReflectionColor ("ReflectionColor", Vector) = (0,0,0,0)
		[Toggle(_CLIP_HIDE)] _CLIP_HIDE ("开启Clip渐隐", Float) = 0
		_AlphaClip ("Clip强度", Range(0, 1)) = 1
		[HideInInspector] _OverlayColor ("叠加的颜色（做受击效果的）", Vector) = (0,0,0,0)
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