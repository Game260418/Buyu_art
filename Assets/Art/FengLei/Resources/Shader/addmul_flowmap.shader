Shader "Boke/Addmul_FlowMap" {
	Properties {
		[HideInInspector] _EmissionColor ("Emission Color", Vector) = (1,1,1,1)
		[HideInInspector] _AlphaCutoff ("Alpha Cutoff ", Range(0, 1)) = 0.5
		[HDR] _MainColor ("MainColor", Vector) = (1,1,1,1)
		_MainTex ("Main Tex", 2D) = "white" {}
		_Main_Desaturate ("Main_Desaturate", Range(0, 1)) = 0
		_qd ("qd", Float) = 0
		_opacity ("opacity", Float) = 0
		_Main_Tex_speed_x ("Main_Tex_speed_x", Float) = 0
		_Main_Tex_speed_y ("Main_Tex_speed_y", Float) = 0
		[Toggle(_FLOWMAP_ON_ON)] _FlowMap_ON ("FlowMap_ON", Float) = 0
		_FlowMap ("FlowMap", 2D) = "white" {}
		_FLOW_SCALE ("FLOW_SCALE", Float) = 0
		_Dissolves ("Dissolves", 2D) = "white" {}
		_Diss_Tex_speed_x ("Diss_Tex_speed_x", Float) = 0
		_Diss_Tex_speed_y ("Diss_Tex_speed_y", Float) = 0
		[Toggle(_FBX_ON)] _fbx ("fbx", Float) = 1
		[Toggle(_1_ON)] _1 ("1-", Float) = 0
		_dissolve1 ("dissolve", Range(0.01, 1)) = 0.4661849
		_dissolvesoftness1 ("dissolvesoftness", Range(0, 1)) = 0
		_Noise ("Noise", 2D) = "white" {}
		[Toggle(_NOISE_CUSTOM_QD_ON)] _Noise_Custom_qd ("Noise_Custom_qd", Float) = 0
		_Noise_qd_x ("Noise_qd_x", Float) = 0
		_Noise_qd_y ("Noise_qd_y", Float) = 0
		_Noise_speed_x ("Noise_speed_x", Float) = 0
		_Noise_speed_y ("Noise_speed_y", Float) = 0
		_Mask ("Mask", 2D) = "white" {}
		_Mask_speed_x ("Mask_speed_x", Float) = 0
		_Mask_speed_y ("Mask_speed_y", Float) = 0
		[Toggle(_MASK_CUSTOM_ZW_ON)] _Mask_Custom_zw ("Mask_Custom_zw", Float) = 0
		[Enum(Off,0,Front,1,Back,2)] __CullMode ("CullMode(Back时背面看不见，Off时双面可见)", Float) = 0
		[Enum(Off,0,On,1)] __ZWrite ("ZWrite(开启时，会写入深度)", Float) = 0
		[Enum(UnityEngine.Rendering.CompareFunction)] __ZTest ("ZTest(深度测试)", Float) = 4
		_StencilRef ("StencilRef(模板测试时的参考值)", Float) = 0
		[Enum(UnityEngine.Rendering.CompareFunction)] _StencilComp ("StencilComp(模板测试的比较方法)", Float) = 0
		[Enum(UnityEngine.Rendering.StencilOp)] _StencilPassOp ("StenciPassOp(模板测试成功时的操作)", Float) = 0
		[Enum(UnityEngine.Rendering.StencilOp)] _StencilFailOp ("StenciFailOp(模板测试失败时的操作)", Float) = 0
	}
	//DummyShaderTextExporter
	SubShader
    {
        Tags
        {
            "RenderType" = "TransparentCutout"
            "Queue" = "AlphaTest"
            "RenderPipeline" = "UniversalPipeline"
            "IgnoreProjector" = "True"
        }
        LOD 200

        Pass
        {
            Name "Forward"
            Tags { "LightMode" = "UniversalForward" }

            Cull [_CullMode]
            ZWrite [_ZWrite]
            ZTest [_ZTest]

            Stencil
            {
                Ref [_StencilRef]
                Comp [_StencilComp]
                Pass [_StencilPassOp]
                Fail [_StencilFailOp]
            }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            // 功能开关
            #pragma shader_feature_local _FLOWMAP_ON_ON
            #pragma shader_feature_local _FBX_ON
            #pragma shader_feature_local _1_ON
            #pragma shader_feature_local _NOISE_CUSTOM_QD_ON
            #pragma shader_feature_local _MASK_CUSTOM_ZW_ON

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            // 纹理对象声明
            TEXTURE2D(_MainTex);       SAMPLER(sampler_MainTex);
            TEXTURE2D(_FlowMap);       SAMPLER(sampler_FlowMap);
            TEXTURE2D(_Dissolves);     SAMPLER(sampler_Dissolves);
            TEXTURE2D(_Noise);         SAMPLER(sampler_Noise);
            TEXTURE2D(_Mask);          SAMPLER(sampler_Mask);

            // 材质属性常量区 (SRP Batcher 兼容)
            CBUFFER_START(UnityPerMaterial)
                float4 _MainTex_ST;
                float4 _FlowMap_ST;
                float4 _Dissolves_ST;
                float4 _Noise_ST;
                float4 _Mask_ST;
                float4 _MainColor;
                float _Main_Desaturate;
                float _qd;
                float _opacity;
                float _Main_Tex_speed_x;
                float _Main_Tex_speed_y;
                float _FLOW_SCALE;
                float _Diss_Tex_speed_x;
                float _Diss_Tex_speed_y;
                float _dissolve1;
                float _dissolvesoftness1;
                float _Noise_qd_x;
                float _Noise_qd_y;
                float _Noise_speed_x;
                float _Noise_speed_y;
                float _Mask_speed_x;
                float _Mask_speed_y;
                float _AlphaCutoff;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv         : TEXCOORD0;
                float4 color      : COLOR;       // 顶点色
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv         : TEXCOORD0;
                float4 vertexColor: TEXCOORD1;
            };

            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                OUT.positionCS = TransformObjectToHClip(IN.positionOS.xyz);
                OUT.uv = IN.uv;
                OUT.vertexColor = IN.color;
                return OUT;
            }

            float4 frag(Varyings IN) : SV_Target
            {
                float time = _Time.y;

                // ---------- 主纹理UV (含滚动) ----------
                float2 mainUV = IN.uv * _MainTex_ST.xy + _MainTex_ST.zw;
                mainUV += float2(_Main_Tex_speed_x, _Main_Tex_speed_y) * time;

                // ---------- FlowMap 扰动 ----------
                #if defined(_FLOWMAP_ON_ON)
                    float2 flowUV = IN.uv * _FlowMap_ST.xy + _FlowMap_ST.zw;
                    float2 flowDir = SAMPLE_TEXTURE2D(_FlowMap, sampler_FlowMap, flowUV).rg;
                    flowDir = flowDir * 2.0 - 1.0;                    // 解码方向向量
                    float flowStrength = _FLOW_SCALE * _qd;
                    mainUV += flowDir * flowStrength;
                #endif

                float4 mainTex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, mainUV);
                float4 color = mainTex * _MainColor;

                // ---------- 去饱和度 ----------
                float gray = dot(color.rgb, float3(0.299, 0.587, 0.114));
                color.rgb = lerp(color.rgb, gray, _Main_Desaturate);

                // ---------- 顶点色 (FBX) ----------
                #if defined(_FBX_ON)
                    color *= IN.vertexColor;
                #endif

                // ---------- Mask 遮罩 ----------
                float2 maskUV = IN.uv * _Mask_ST.xy + _Mask_ST.zw;
                maskUV += float2(_Mask_speed_x, _Mask_speed_y) * time;
                #if defined(_MASK_CUSTOM_ZW_ON)
                    // 原始属性未提供自定义ZW数值，此处保持默认采样
                #endif
                float maskVal = SAMPLE_TEXTURE2D(_Mask, sampler_Mask, maskUV).r;

                // ---------- 噪声 ----------
                float2 noiseUV = IN.uv * _Noise_ST.xy + _Noise_ST.zw;
                noiseUV += float2(_Noise_speed_x, _Noise_speed_y) * time;
                #if defined(_NOISE_CUSTOM_QD_ON)
                    noiseUV = IN.uv * float2(_Noise_qd_x, _Noise_qd_y)
                            + float2(_Noise_speed_x, _Noise_speed_y) * time;
                #endif
                float noiseVal = SAMPLE_TEXTURE2D(_Noise, sampler_Noise, noiseUV).r;

                // ---------- 溶解 ----------
                float2 dissUV = IN.uv * _Dissolves_ST.xy + _Dissolves_ST.zw;
                dissUV += float2(_Diss_Tex_speed_x, _Diss_Tex_speed_y) * time;
                float dissVal = SAMPLE_TEXTURE2D(_Dissolves, sampler_Dissolves, dissUV).r;
                dissVal *= noiseVal;   // 用噪声增加不规则溶解

                float dissolveAlpha;
                #if defined(_1_ON)
                    float soft = _dissolvesoftness1;
                    dissolveAlpha = smoothstep(_dissolve1 - soft, _dissolve1 + soft, dissVal);
                #else
                    dissolveAlpha = 1.0;
                #endif

                // ---------- 合成最终Alpha并裁剪 ----------
                float finalAlpha = color.a * _opacity * maskVal * dissolveAlpha;
                clip(finalAlpha - _AlphaCutoff);

                // 输出颜色，Alpha固定为1（使用AlphaTest裁剪，无需混合）
                return float4(color.rgb, 1.0);
            }
            ENDHLSL
        }
    }

    Fallback "Hidden/InternalErrorShader"
    // CustomEditor "ASEMaterialInspector"
}