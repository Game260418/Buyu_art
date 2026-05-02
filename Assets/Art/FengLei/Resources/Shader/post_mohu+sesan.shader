Shader "Boke/Post_MoHu+SeSan" {
	Properties {
		[HideInInspector] _AlphaCutoff ("Alpha Cutoff ", Range(0, 1)) = 0.5
		[HideInInspector] _EmissionColor ("Emission Color", Vector) = (1,1,1,1)
		[ASEBegin] [KeywordEnum(X8,X16,X21,X26)] _Numberofsamples ("偏移次数", Float) = 0
		[Enum(ON,0,OFF,1)] _Float5 ("是否加上曲线控制（UV2_U）", Float) = 1
		_U ("U方向中心偏移", Range(0, 1)) = 0.5
		_V ("V方向中心偏移", Range(0, 1)) = 0.5
		_blur ("blur", Float) = 0
		_mask ("mask", 2D) = "white" {}
		_mask_Scale ("mask_Scale", Range(0, 1)) = 0
		_Float6 ("色散占比", Range(0, 1)) = 0.5
		[ASEEnd] [Enum(ON,0,OFF,1)] _Float7 ("色散占比控制是否加上曲线控制（UV2_V）", Float) = 1
		[Enum(Off,0,Front,1,Back,2)] __CullMode ("CullMode(Back时背面看不见，Off时双面可见)", Float) = 0
		[Enum(Off,0,On,1)] __ZWrite ("ZWrite(开启时，会写入深度)", Float) = 0
		_StencilRef ("StencilRef(模板测试时的参考值)", Float) = 0
		[Enum(UnityEngine.Rendering.CompareFunction)] _StencilComp ("StencilComp(模板测试的比较方法)", Float) = 0
		[Enum(UnityEngine.Rendering.StencilOp)] _StencilPassOp ("StenciPassOp(模板测试成功时的操作)", Float) = 0
		[Enum(UnityEngine.Rendering.StencilOp)] _StencilFailOp ("StenciFailOp(模板测试失败时的操作)", Float) = 0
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
	Fallback "Hidden/InternalErrorShader"
	//CustomEditor "UnityEditor.ShaderGraph.PBRMasterGUI"
}