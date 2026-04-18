Shader "WeShoot/Particles/Alpha_SoftDissovle_Flip" {
	Properties {
		_Color ("Color", Vector) = (0.07843138,0.3921569,0.7843137,1)
		_MainTex ("Main texture", 2D) = "white" {}
		_NoiseTex ("Noise Texture", 2D) = "white" {}
		_BlendThresld ("Blend Thresld", Float) = 0.1
		_DissolveSoftValue ("溶解软硬", Range(0.5, 1)) = 0.5
		_LutTex ("Lut Texture", 2D) = "white" {}
		_LightStrenth ("Light Strentch", Float) = 1
		_Threshold ("Threshold", Float) = 0
		[Toggle(_MESH_ON)] _MeshOn ("Mesh On", Float) = 0
		_DissoveRate ("Dissove Rate(As Particle alpha)", Range(0, 1)) = 0
		[Toggle] _DissoveMaskSwitch ("Dissove Mask Switch(As Particle vertex R)", Float) = 0
		_ScaleX ("Screen X Scale", Float) = 1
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
}