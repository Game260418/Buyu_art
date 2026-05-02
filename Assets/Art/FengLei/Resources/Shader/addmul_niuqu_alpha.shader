Shader "Boke/Addmul_niuqu_alpha" {
	Properties {
		[HideInInspector] _EmissionColor ("Emission Color", Vector) = (1,1,1,1)
		[HideInInspector] _AlphaCutoff ("Alpha Cutoff ", Range(0, 1)) = 0.5
		[ASEBegin] _Color ("Color", Vector) = (1,1,1,1)
		_MainTex ("Main Tex", 2D) = "white" {}
		_qd ("qd", Float) = 0
		_opacity ("opacity", Float) = 0
		_Main_Tex_speed_x ("Main_Tex_speed_x", Float) = 0
		_Main_Tex_speed_y ("Main_Tex_speed_y", Float) = 0
		_Noise ("Noise", 2D) = "white" {}
		_Noise_qd_y ("Noise_qd_y", Float) = 0
		_Noise_qd_x ("Noise_qd_x", Float) = 0
		_Noise_speed_x ("Noise_speed_x", Float) = 0
		_Noise_speed_y ("Noise_speed_y", Float) = 0
		_Mask ("Mask", 2D) = "white" {}
		_Mask_speed_x ("Mask_speed_x", Float) = 0
		_Mask_speed_y ("Mask_speed_y", Float) = 0
		_Mask2 ("Mask2", 2D) = "white" {}
		_Mask2_speed_x ("Mask2_speed_x", Float) = 0
		_Mask2_speed_y ("Mask2_speed_y", Float) = 0
		[Toggle(_EnableGray_ON)] _EnableGray ("EnableGray", Float) = 0
		[ASEEnd] _GrayIntensity ("GrayIntensity", Range(0, 1)) = 1
		[Enum(Off,0,Front,1,Back,2)] __CullMode ("CullMode(Back时背面看不见，Off时双面可见)", Float) = 0
		[Enum(Off,0,On,1)] __ZWrite ("ZWrite(开启时，会写入深度)", Float) = 0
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
            "RenderType" = "Transparent"                // ★ 改为 Transparent，支持半透明
            "Queue" = "Transparent"                     // ★ 渲染队列：Transparent
            "RenderPipeline" = "UniversalPipeline"
            "IgnoreProjector" = "True"
        }
        LOD 200

        // ★ 启用 Alpha 混合：源Alpha + 逆Alpha
        Blend SrcAlpha OneMinusSrcAlpha

        Pass
        {
            Name "Forward"
            Tags { "LightMode" = "UniversalForward" }

            Cull [_CullMode]
            ZWrite [_ZWrite]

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

            #pragma shader_feature_local _EnableGray_ON

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            TEXTURE2D(_MainTex);       SAMPLER(sampler_MainTex);
            TEXTURE2D(_Noise);         SAMPLER(sampler_Noise);
            TEXTURE2D(_Mask);          SAMPLER(sampler_Mask);
            TEXTURE2D(_Mask2);         SAMPLER(sampler_Mask2);

            CBUFFER_START(UnityPerMaterial)
                float4 _MainTex_ST;
                float4 _Color;
                float _Main_Desaturate;
                float _qd;
                float _opacity;
                float _Main_Tex_speed_x;
                float _Main_Tex_speed_y;
                float _Noise_qd_x;
                float _Noise_qd_y;
                float _Noise_speed_x;
                float _Noise_speed_y;
                float _Mask_speed_x;
                float _Mask_speed_y;
                float _Mask2_speed_x;
                float _Mask2_speed_y;
                float _GrayIntensity;
                float _AlphaCutoff;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv         : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv         : TEXCOORD0;
            };

            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                OUT.positionCS = TransformObjectToHClip(IN.positionOS.xyz);
                OUT.uv = IN.uv;
                return OUT;
            }

            float4 frag(Varyings IN) : SV_Target
            {
                float time = _Time.y;

                // 1. 主纹理 UV（Tiling/Offset + 滚动）
                float2 mainUV = IN.uv * _MainTex_ST.xy + _MainTex_ST.zw;
                mainUV += float2(_Main_Tex_speed_x, _Main_Tex_speed_y) * time;

                // 2. 噪声扭曲 (niuqu)
                float2 noiseUV = IN.uv * float2(_Noise_qd_x, _Noise_qd_y)
                               + float2(_Noise_speed_x, _Noise_speed_y) * time;
                float4 noise = SAMPLE_TEXTURE2D(_Noise, sampler_Noise, noiseUV);
                float2 twistDir = noise.rg * 2.0 - 1.0;
                mainUV += twistDir * _qd;

                // 3. 采样主纹理并调制颜色
                float4 mainTex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, mainUV);
                float4 color = mainTex * _Color;

                // 4. 可选的灰度效果
                #if defined(_EnableGray_ON)
                    float gray = dot(color.rgb, float3(0.299, 0.587, 0.114));
                    color.rgb = lerp(color.rgb, gray, _GrayIntensity);
                #endif

                // 5. 遮罩1
                float2 maskUV = IN.uv + float2(_Mask_speed_x, _Mask_speed_y) * time;
                float mask1 = SAMPLE_TEXTURE2D(_Mask, sampler_Mask, maskUV).r;

                // 6. 遮罩2
                float2 mask2UV = IN.uv + float2(_Mask2_speed_x, _Mask2_speed_y) * time;
                float mask2 = SAMPLE_TEXTURE2D(_Mask2, sampler_Mask2, mask2UV).r;

                // 7. 合成最终 Alpha（主纹理的 A 通道 × 整体不透明度 × 双遮罩）
                float finalAlpha = color.rgb * _opacity * mask1 * mask2;

                // 8. 可选的 Alpha 裁剪（若需要硬边可保留，通常设为 0 即可依赖混合）
                clip(finalAlpha - _AlphaCutoff);

                // 9. ★ 输出颜色，并传递真实的 Alpha 值用于混合
                return float4(color.rgb, finalAlpha);
            }
            ENDHLSL
        }
    }

    Fallback "Hidden/InternalErrorShader"
}