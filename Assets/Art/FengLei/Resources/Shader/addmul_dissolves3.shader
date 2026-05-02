Shader "Boke/Addmul_Dissolves3" {
	Properties {
		[HideInInspector] _EmissionColor ("Emission Color", Vector) = (1,1,1,1)
		[HideInInspector] _AlphaCutoff ("Alpha Cutoff ", Range(0, 1)) = 0.5
		[ASEBegin] _Color ("Color", Vector) = (1,1,1,1)
		_MainTex ("Main Tex", 2D) = "white" {}
		_qd ("qd", Float) = 1
		_opacity ("opacity", Float) = 0.5
		_Main_Tex_speed_x ("Main_Tex_speed_x", Float) = 0
		_Main_Tex_speed_y ("Main_Tex_speed_y", Float) = 0
		_Noise ("Noise", 2D) = "white" {}
		_Noise_qd_x ("Noise_qd_x", Float) = 0
		_Noise_qd_y ("Noise_qd_y", Float) = 0
		_Noise_speed_x ("Noise_speed_x", Float) = 0
		_Noise_speed_y ("Noise_speed_y", Float) = 0
		_Mask ("Mask", 2D) = "white" {}
		[Toggle(_MASK_RA_ON)] _Mask_RA ("Mask_R&A", Float) = 0
		_Mask_speed_x ("Mask_speed_x", Float) = 0
		_Mask_speed_y ("Mask_speed_y", Float) = 0
		_Dissolves ("Dissolves", 2D) = "white" {}
		_Diss ("Diss", Float) = 0.3
		_Diss_speed_x ("Diss_speed_x", Float) = 0
		_Diss_speed_y ("Diss_speed_y", Float) = 0
		_Noise_Diss ("Noise_Diss", 2D) = "white" {}
		_Noise_Diss_qd_x ("Noise_Diss_qd_x", Float) = 0
		_Noise_Diss_qd_y ("Noise_Diss_qd_y", Float) = 0
		_Noise_Diss_speed_x ("Noise_Diss_speed_x", Float) = 0
		_Noise_Diss_speed_y ("Noise_Diss_speed_y", Float) = 0
		_Outline ("Outline", Float) = 0.01
		_Color_Outline ("Color_Outline", Vector) = (1,0,0,1)
		_Color_Outline_qd ("Color_Outline_qd", Float) = 3
		[Toggle(_MAIN_CUSTOM_XY_ON)] _Main_Custom_xy ("Main_Custom_xy", Float) = 0
		[Toggle(_MASK_CUSTOM2_XY_ON)] _Mask_Custom2_xy ("Mask_Custom2_xy", Float) = 0
		[Toggle(_DISS_CUSTOM_ZW_ON)] _Diss_Custom_zw ("Diss_Custom_zw", Float) = 0
		[Toggle(_1_ON)] _1 ("1-", Float) = 0
		[ASEEnd] [Toggle(_COLOR_ALPHA_ON)] _Color_Alpha ("Color_Alpha", Float) = 0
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
            "RenderType" = "Transparent"
            "Queue" = "Transparent"
            "RenderPipeline" = "UniversalPipeline"
            "IgnoreProjector" = "True"
        }
        LOD 200

        Pass
        {
            Name "ForwardUnlit"
            Tags { "LightMode" = "UniversalForward" }

            // 透明混合模式
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite [_ZWrite]
            Cull [__CullMode]

            // 模板测试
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
            #pragma target 3.5

            // 特性开关
            #pragma shader_feature_local _FBX_ON
            #pragma shader_feature_local _1_ON
            #pragma shader_feature_local _RAMP_SWITCH_ON
            #pragma shader_feature_local _MAIN_CUSTOM_XY_ON
            #pragma shader_feature_local _NOISE_CUSTOM_Z_ON

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            // ----------------------------------------------
            // 纹理声明
            // ----------------------------------------------
            TEXTURE2D(_MainTex);        SAMPLER(sampler_MainTex);
            TEXTURE2D(_Noise);          SAMPLER(sampler_Noise);
            TEXTURE2D(_Dissolves);      SAMPLER(sampler_Dissolves);
            TEXTURE2D(_Mask);           SAMPLER(sampler_Mask);
            TEXTURE2D(_Ramp);           SAMPLER(sampler_Ramp);

            // ----------------------------------------------
            // CBUFFER 材质属性（SRP Batcher 兼容）
            // ----------------------------------------------
            CBUFFER_START(UnityPerMaterial)
                float4 _Color;
                float4 _MainTex_ST;
                float _qd;
                float _opacity;
                float _Mian_Tex_speed_x;
                float _Mian_Tex_speed_y;

                float4 _Noise_ST;
                float _Noise_qd_x;
                float _Noise_qd_y;
                float _Noise_Tex_speed_x;
                float _Noise_Tex_speed_y;

                float4 _Dissolves_ST;
                float _Diss_Tex_speed_x;
                float _Diss_Tex_speed_y;
                float _dissolve;
                float _dissolvesoftness;

                float4 _Mask_ST;
                float _Mask_speed_x;
                float _Mask_speed_y;

                float4 _Ramp_TillingOffset;
                float4 _Color_Ramp;
            CBUFFER_END

            // ----------------------------------------------
            // 顶点输入输出结构
            // ----------------------------------------------
            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv0 : TEXCOORD0;
                float2 uv1 : TEXCOORD1;          // 第二套 UV（用于 _1_ON 开关）
                float4 color : COLOR;             // 顶点颜色
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv_Main : TEXCOORD0;       // 主纹理 UV
                float2 uv_Noise : TEXCOORD1;      // 噪声纹理 UV
                float2 uv_Dissolve : TEXCOORD2;   // 溶解纹理 UV
                float2 uv_Mask : TEXCOORD3;       // 遮罩纹理 UV
                float4 color : COLOR;             // 顶点颜色
            };

            // ==========================================
            // 辅助函数：UV 流动
            // ==========================================
            float2 ScrollUV(float2 uv, float speedX, float speedY, float time)
            {
                uv.x += time * speedX;
                uv.y += time * speedY;
                return uv;
            }

            // ==========================================
            // 顶点着色器
            // ==========================================
            Varyings vert(Attributes input)
            {
                Varyings output;
                // 标准顶点变换
                VertexPositionInputs posInput = GetVertexPositionInputs(input.positionOS.xyz);
                output.positionCS = posInput.positionCS;

                // 选择使用的 UV 集
                float2 baseUV = input.uv0;
                #ifdef _1_ON
                    baseUV = input.uv1;
                #endif

                // 主纹理 UV（带 Tiling/Offset）
                output.uv_Main = TRANSFORM_TEX(baseUV, _MainTex);
                // 噪声纹理 UV
                output.uv_Noise = TRANSFORM_TEX(baseUV, _Noise);
                // 溶解纹理 UV
                output.uv_Dissolve = TRANSFORM_TEX(baseUV, _Dissolves);
                // 遮罩纹理 UV
                output.uv_Mask = TRANSFORM_TEX(baseUV, _Mask);

                // 顶点颜色传递
                output.color = input.color;

                return output;
            }

            // ==========================================
            // 片段着色器（实现溶解、扭曲、Ramp 等特效）
            // ==========================================
            half4 frag(Varyings input) : SV_Target
            {
                float time = _Time.y;

                // ========== 1. 噪声纹理采样（用于 UV 扭曲） ==========
                float2 noiseUV = ScrollUV(input.uv_Noise, _Noise_Tex_speed_x, _Noise_Tex_speed_y, time);
                half4 noiseTex = SAMPLE_TEXTURE2D(_Noise, sampler_Noise, noiseUV);
                // 将噪声值映射到 [-1,1] 并乘强度
                float2 distortion = float2(
                    (noiseTex.r - 0.5) * 2.0 * _Noise_qd_x,
                    (noiseTex.g - 0.5) * 2.0 * _Noise_qd_y
                );

                // ========== 2. 主纹理采样（带滚动 + 扭曲） ==========
                float2 mainUV = ScrollUV(input.uv_Main, _Mian_Tex_speed_x, _Mian_Tex_speed_y, time);
                // 可选：使用自定义 UV 通道（_MAIN_CUSTOM_XY_ON 未在示例中使用，但可扩展）
                mainUV += distortion;   // 添加扭曲偏移
                half4 mainTex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, mainUV);
                half3 finalColor = mainTex.rgb * _Color.rgb * _qd;

                // ========== 3. 溶解纹理采样与裁剪 ==========
                float2 dissolveUV = ScrollUV(input.uv_Dissolve, _Diss_Tex_speed_x, _Diss_Tex_speed_y, time);
                half dissolveValue = SAMPLE_TEXTURE2D(_Dissolves, sampler_Dissolves, dissolveUV).r;
                // 溶解阈值：低于 _dissolve 则丢弃
                float dissolveCut = dissolveValue - _dissolve;
                float dissolveAlpha = saturate(dissolveCut / max(_dissolvesoftness, 0.001));
                clip(dissolveCut);               // 完全溶解区域丢弃像素

                // ========== 4. 遮罩采样 ==========
                float2 maskUV = ScrollUV(input.uv_Mask, _Mask_speed_x, _Mask_speed_y, time);
                half maskValue = SAMPLE_TEXTURE2D(_Mask, sampler_Mask, maskUV).r;

                // ========== 5. 渐变映射（Ramp） ==========
                #ifdef _RAMP_SWITCH_ON
                    // 使用溶解值作为 ramp 采样坐标（也可用灰度或其他）
                    float rampCoord = dissolveValue;   // 使用溶解贴图值做映射
                    float2 rampUV = float2(rampCoord, 0.5) * _Ramp_TillingOffset.xy + _Ramp_TillingOffset.zw;
                    half4 rampTex = SAMPLE_TEXTURE2D(_Ramp, sampler_Ramp, rampUV);
                    finalColor *= rampTex.rgb * _Color_Ramp.rgb;
                #endif

                // ========== 6. 最终透明度计算 ==========
                // 基础透明度：主纹理 alpha * 材质 alpha * opacity * 遮罩值 * 顶点颜色 alpha
                half finalAlpha = mainTex.a * _Color.a * _opacity * maskValue * input.color.a;
                // 应用溶解软化：溶解区域透明度逐渐降低
                finalAlpha *= dissolveAlpha;

                // 顶点颜色调制（如果启用 _FBX_ON）
                #ifdef _FBX_ON
                    finalColor *= input.color.rgb;
                    finalAlpha *= input.color.a;
                #endif

                return half4(finalColor, finalAlpha);
            }
            ENDHLSL
        }
    }
    Fallback "Universal Render Pipeline/Unlit"
}