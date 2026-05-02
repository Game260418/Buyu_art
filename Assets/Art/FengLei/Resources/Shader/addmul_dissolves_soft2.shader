Shader "Boke/Addmul_Dissolves_soft2" {
	Properties {
		[HideInInspector] _EmissionColor ("Emission Color", Vector) = (1,1,1,1)
		[HideInInspector] _AlphaCutoff ("Alpha Cutoff ", Range(0, 1)) = 0.5
		[ASEBegin] _Color ("Color", Vector) = (1,1,1,1)
		_MainTex ("Main Tex", 2D) = "white" {}
		_qd ("qd", Float) = 1
		_opacity ("opacity", Float) = 1
		_Mian_Tex_speed_x ("Mian_Tex_speed_x", Float) = 0
		_Mian_Tex_speed_y ("Mian_Tex_speed_y", Float) = 0
		_Noise ("Noise", 2D) = "white" {}
		_Noise_qd_x ("Noise_qd_x", Float) = 0
		_Noise_qd_y ("Noise_qd_y", Float) = 0
		_Noise_Tex_speed_x ("Noise_Tex_speed_x", Float) = 0
		_Noise_Tex_speed_y ("Noise_Tex_speed_y", Float) = 0
		_Dissolves ("Dissolves", 2D) = "white" {}
		_Diss_Tex_speed_x ("Diss_Tex_speed_x", Float) = 0
		_Diss_Tex_speed_y ("Diss_Tex_speed_y", Float) = 0
		_dissolve ("dissolve", Range(0.01, 1)) = 0.4661849
		_dissolvesoftness ("dissolvesoftness", Range(0, 1)) = 0
		_Mask ("Mask", 2D) = "white" {}
		_Mask_speed_x ("Mask_speed_x", Float) = 0
		_Mask_speed_y ("Mask_speed_y", Float) = 0
		[Toggle(_FBX_ON)] _fbx ("fbx", Float) = 1
		[Toggle(_1_ON)] _1 ("1-", Float) = 0
		[Toggle(_RAMP_SWITCH_ON)] _Ramp_Switch ("Ramp_Switch", Float) = 0
		_Ramp ("Ramp", 2D) = "white" {}
		[HDR] _Color_Ramp ("Color_Ramp", Vector) = (1,1,1,1)
		_Ramp_TillingOffset ("Ramp_Tilling&Offset", Vector) = (1,1,0,0)
		[Toggle(_MAIN_CUSTOM_XY_ON)] _Main_Custom_xy ("Main_Custom_xy", Float) = 0
		[ASEEnd] [Toggle(_NOISE_CUSTOM_Z_ON)] _Noise_Custom_z ("Noise_Custom_z", Float) = 0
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

            // 透明混合（标准 Alpha 混合）
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite [_ZWrite]
            Cull [__CullMode]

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

            // 特性开关（用于条件编译）
            #pragma shader_feature_local _1_ON
            #pragma shader_feature_local _FBX_ON
            #pragma shader_feature_local _RAMP_SWITCH_ON
            #pragma shader_feature_local _MAIN_CUSTOM_XY_ON
            #pragma shader_feature_local _NOISE_CUSTOM_Z_ON

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            // ----------------------------------------------
            // 纹理和采样器声明
            // ----------------------------------------------
            TEXTURE2D(_MainTex);    SAMPLER(sampler_MainTex);
            TEXTURE2D(_Noise);      SAMPLER(sampler_Noise);
            TEXTURE2D(_Dissolves);  SAMPLER(sampler_Dissolves);
            TEXTURE2D(_Mask);       SAMPLER(sampler_Mask);
            TEXTURE2D(_Ramp);       SAMPLER(sampler_Ramp);

            // ----------------------------------------------
            // 材质属性缓冲区（SRP Batcher 兼容）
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
            // 顶点输入结构
            // ----------------------------------------------
            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv0 : TEXCOORD0;
                float2 uv1 : TEXCOORD1;          // 第二套 UV（可选）
                float4 color : COLOR;            // 顶点颜色
            };

            // ----------------------------------------------
            // 顶点输出结构
            // ----------------------------------------------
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
            // 辅助函数：UV 滚动（基于时间）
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

                // 标准顶点变换（模型空间 -> 裁剪空间）
                VertexPositionInputs posInput = GetVertexPositionInputs(input.positionOS.xyz);
                output.positionCS = posInput.positionCS;

                // 选择使用的 UV 集（默认 UV0，_1_ON 时使用 UV1）
                float2 baseUV = input.uv0;
                #ifdef _1_ON
                    baseUV = input.uv1;
                #endif

                // 主纹理 UV（应用 Tiling/Offset）
                output.uv_Main = TRANSFORM_TEX(baseUV, _MainTex);
                // 噪声纹理 UV
                output.uv_Noise = TRANSFORM_TEX(baseUV, _Noise);
                // 溶解纹理 UV
                output.uv_Dissolve = TRANSFORM_TEX(baseUV, _Dissolves);
                // 遮罩纹理 UV
                output.uv_Mask = TRANSFORM_TEX(baseUV, _Mask);

                // 传递顶点颜色（可能带 Alpha 信息）
                output.color = input.color;

                return output;
            }

            // ==========================================
            // 片段着色器（实现溶解、扭曲、Ramp 等特效）
            // ==========================================
            half4 frag(Varyings input) : SV_Target
            {
                float time = _Time.y;

                // ---------- 1. 噪声纹理采样（用于 UV 扭曲） ----------
                // 噪声 UV 滚动
                float2 noiseUV = ScrollUV(input.uv_Noise, _Noise_Tex_speed_x, _Noise_Tex_speed_y, time);
                half4 noiseTex = SAMPLE_TEXTURE2D(_Noise, sampler_Noise, noiseUV);
                // 将噪声值从 [0,1] 映射到 [-1,1]，乘以扭曲强度
                float2 distortion = float2(
                    (noiseTex.r - 0.5) * 2.0 * _Noise_qd_x,
                    (noiseTex.g - 0.5) * 2.0 * _Noise_qd_y
                );

                // ---------- 2. 主纹理采样（滚动 + 扭曲） ----------
                float2 mainUV = ScrollUV(input.uv_Main, _Mian_Tex_speed_x, _Mian_Tex_speed_y, time);
                mainUV += distortion;   // 叠加扭曲偏移
                half4 mainTex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, mainUV);
                half3 finalColor = mainTex.rgb * _Color.rgb * _qd;

                // ---------- 3. 溶解纹理采样与裁剪 ----------
                float2 dissolveUV = ScrollUV(input.uv_Dissolve, _Diss_Tex_speed_x, _Diss_Tex_speed_y, time);
                half dissolveValue = SAMPLE_TEXTURE2D(_Dissolves, sampler_Dissolves, dissolveUV).r;
                // 溶解阈值：值小于 _dissolve 则丢弃像素
                float dissolveCut = dissolveValue - _dissolve;
                float dissolveAlpha = saturate(dissolveCut / max(_dissolvesoftness, 0.001));
                clip(dissolveCut);               // 完全溶解部分直接丢弃

                // ---------- 4. 遮罩采样（滚动，R 通道作为强度） ----------
                float2 maskUV = ScrollUV(input.uv_Mask, _Mask_speed_x, _Mask_speed_y, time);
                half maskValue = SAMPLE_TEXTURE2D(_Mask, sampler_Mask, maskUV).r;

                // ---------- 5. 渐变映射（Ramp，可选） ----------
                #ifdef _RAMP_SWITCH_ON
                    // 使用 dissolveValue（溶解贴图的值）作为 Ramp 采样坐标，创造颜色渐变
                    float2 rampUV = float2(dissolveValue, 0.5);
                    rampUV = rampUV * _Ramp_TillingOffset.xy + _Ramp_TillingOffset.zw;
                    half4 rampTex = SAMPLE_TEXTURE2D(_Ramp, sampler_Ramp, rampUV);
                    finalColor *= rampTex.rgb * _Color_Ramp.rgb;
                #endif

                // ---------- 6. 最终透明度计算 ----------
                // 基础透明度 = 主纹理 Alpha × 材质 Alpha × opcity × 遮罩值 × 顶点颜色 Alpha
                half finalAlpha = mainTex.a * _Color.a * _opacity * maskValue * input.color.a;
                // 溶解软化：透明度随溶解边缘渐变
                finalAlpha *= dissolveAlpha;

                // ---------- 7. 顶点颜色调制（如果启用 _FBX_ON） ----------
                #ifdef _FBX_ON
                    finalColor *= input.color.rgb;
                    // 注意：顶点颜色 Alpha 已经在上面乘过了，这里只乘 RGB
                #endif

                return half4(finalColor, finalAlpha);
            }
            ENDHLSL
        }
    }

    Fallback "Universal Render Pipeline/Unlit"
}