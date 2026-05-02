Shader "Boke/Addmul_niuqu" {
	Properties {
		[HideInInspector] _EmissionColor ("Emission Color", Vector) = (1,1,1,1)
		[HideInInspector] _AlphaCutoff ("Alpha Cutoff ", Range(0, 1)) = 0.5
		_Color ("Color", Vector) = (1,1,1,1)
		_MainTex ("Main Tex", 2D) = "white" {}
		_MainTexRotater ("MainTexRotater", Range(0, 360)) = 0
		_MainTexRotateSpeed ("MainTexRotateSpeed", Float) = 0
		_Main_Desaturate ("Main_Desaturate", Range(0, 1)) = 0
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
		_MaskRotator ("MaskRotator", Range(0, 360)) = 0
		_MaskRotateSpeed ("MaskRotateSpeed", Float) = 0
		_Mask_speed_x ("Mask_speed_x", Float) = 0
		_Mask_speed_y ("Mask_speed_y", Float) = 0
		_Mask2 ("Mask2", 2D) = "white" {}
		_Mask2Rotator ("Mask2Rotator", Range(0, 360)) = 0
		_Mask2RotateSpeed ("Mask2RotateSpeed", Float) = 0
		_Mask2_speed_x ("Mask2_speed_x", Float) = 0
		_Mask2_speed_y ("Mask2_speed_y", Float) = 0
		[Enum(Off,0,Front,1,Back,2)] __CullMode ("CullMode(Back时背面看不见，Off时双面可见)", Float) = 0
		[Enum(Off,0,On,1)] __ZWrite ("ZWrite(开启时，会写入深度)", Float) = 0
		[Enum(UnityEngine.Rendering.CompareFunction)] __ZTest ("ZTest(深度测试)", Float) = 4
		_StencilRef ("StencilRef(模板测试时的参考值)", Float) = 0
		[Enum(UnityEngine.Rendering.CompareFunction)] _StencilComp ("StencilComp(模板测试的比较方法)", Float) = 0
		[Enum(UnityEngine.Rendering.StencilOp)] _StencilPassOp ("StenciPassOp(模板测试成功时的操作)", Float) = 0
		[Enum(UnityEngine.Rendering.StencilOp)] _StencilFailOp ("StenciFailOp(模板测试失败时的操作)", Float) = 0
		[Toggle(UNITY_UI_CLIP_RECT)] _UNITY_UI_CLIP_RECT ("启用粒子遮罩", Float) = 0
	}
	//DummyShaderTextExporter
	SubShader
    {
        // URP 透明特效标签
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

            // 渲染状态
            Cull [__CullMode]
            ZWrite [__ZWrite]
            ZTest [__ZTest]
            Blend SrcAlpha OneMinusSrcAlpha   // 标准透明混合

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

            // 开关：Unity UI 裁剪矩形
            #pragma shader_feature_local UNITY_UI_CLIP_RECT

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            // ----------------------------------------------
            // 纹理和采样器声明（SRP Batcher 兼容）
            // ----------------------------------------------
            TEXTURE2D(_MainTex);    SAMPLER(sampler_MainTex);
            TEXTURE2D(_Noise);      SAMPLER(sampler_Noise);
            TEXTURE2D(_Mask);       SAMPLER(sampler_Mask);
            TEXTURE2D(_Mask2);      SAMPLER(sampler_Mask2);

            // ----------------------------------------------
            // 材质属性缓冲区
            // ----------------------------------------------
            CBUFFER_START(UnityPerMaterial)
                float4 _Color;
                float4 _MainTex_ST;
                float _MainTexRotater;
                float _MainTexRotateSpeed;
                float _Main_Desaturate;
                float _qd;
                float _opacity;
                float _Main_Tex_speed_x;
                float _Main_Tex_speed_y;

                float4 _Noise_ST;
                float _Noise_qd_x;
                float _Noise_qd_y;
                float _Noise_speed_x;
                float _Noise_speed_y;

                float4 _Mask_ST;
                float _MaskRotator;
                float _MaskRotateSpeed;
                float _Mask_speed_x;
                float _Mask_speed_y;

                float4 _Mask2_ST;
                float _Mask2Rotator;
                float _Mask2RotateSpeed;
                float _Mask2_speed_x;
                float _Mask2_speed_y;
            CBUFFER_END

            // UI 裁剪矩形（需要时由外部脚本传入）
            #ifdef UNITY_UI_CLIP_RECT
                float4 _ClipRect;
            #endif

            // ----------------------------------------------
            // 顶点输入结构
            // ----------------------------------------------
            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;          // 顶点颜色（可选）
            };

            // ----------------------------------------------
            // 顶点输出结构
            // ----------------------------------------------
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
                #ifdef UNITY_UI_CLIP_RECT
                    float2 worldPosition : TEXCOORD1;
                #endif
            };

            // ==========================================
            // 辅助函数：UV 旋转（绕中心点 0.5,0.5）
            // ==========================================
            float2 RotateUV(float2 uv, float angleDegrees)
            {
                float rad = radians(angleDegrees);
                float s, c;
                sincos(rad, s, c);
                float2 centered = uv - 0.5;
                float2 rotated;
                rotated.x = centered.x * c - centered.y * s;
                rotated.y = centered.x * s + centered.y * c;
                return rotated + 0.5;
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
                // 传递 UV（应用主纹理的 Tiling/Offset）
                output.uv = TRANSFORM_TEX(input.uv, _MainTex);
                // 传递顶点颜色
                output.color = input.color;

                #ifdef UNITY_UI_CLIP_RECT
                    // 世界空间位置（用于裁剪矩形）
                    output.worldPosition = posInput.positionWS.xy;
                #endif
                return output;
            }

            // ==========================================
            // 片段着色器（实现金粉扭曲特效）
            // ==========================================
            half4 frag(Varyings input) : SV_Target
            {
                // ************ 1. 基础 UV 和全局时间 ************
                float2 baseUV = input.uv;
                float time = _Time.y;

                // ************ 2. Noise 纹理采样：用于产生扭曲偏移 ************
                // Noise UV 流动
                float2 noiseUV = TRANSFORM_TEX(baseUV, _Noise);
                noiseUV.x += time * _Noise_speed_x;
                noiseUV.y += time * _Noise_speed_y;
                half4 noiseTex = SAMPLE_TEXTURE2D(_Noise, sampler_Noise, noiseUV);
                // 将 [0,1] 映射到 [-1,1]，并乘以强度系数
                float2 distortion = float2(
                    (noiseTex.r - 0.5) * 2.0 * _Noise_qd_x,
                    (noiseTex.g - 0.5) * 2.0 * _Noise_qd_y
                );

                // ************ 3. 主纹理 UV 处理（旋转 + 流动 + 扭曲）************
                // 旋转角度随时间变化
                float mainRotateAngle = _MainTexRotater + time * _MainTexRotateSpeed;
                float2 mainUV = RotateUV(baseUV, mainRotateAngle);
                // 流动
                mainUV.x += time * _Main_Tex_speed_x;
                mainUV.y += time * _Main_Tex_speed_y;
                // 叠加扭曲偏移
                mainUV += distortion;

                // 采样主纹理
                half4 mainColor = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, mainUV);

                // ************ 4. 去饱和度处理 ************
                half gray = dot(mainColor.rgb, half3(0.299, 0.587, 0.114));
                half3 desaturatedColor = lerp(mainColor.rgb, gray, _Main_Desaturate);

                // ************ 5. Mask（第一层遮罩）处理 ************
                // Mask UV：旋转 + 流动
                float maskRotateAngle = _MaskRotator + time * _MaskRotateSpeed;
                float2 maskUV = RotateUV(baseUV, maskRotateAngle);
                maskUV.x += time * _Mask_speed_x;
                maskUV.y += time * _Mask_speed_y;
                // 采样 Mask（使用 R 通道作为遮罩值）
                half maskValue = SAMPLE_TEXTURE2D(_Mask, sampler_Mask, maskUV).r;

                // ************ 6. Mask2（第二层遮罩）处理 ************
                float mask2RotateAngle = _Mask2Rotator + time * _Mask2RotateSpeed;
                float2 mask2UV = RotateUV(baseUV, mask2RotateAngle);
                mask2UV.x += time * _Mask2_speed_x;
                mask2UV.y += time * _Mask2_speed_y;
                half mask2Value = SAMPLE_TEXTURE2D(_Mask2, sampler_Mask2, mask2UV).r;

                // ************ 7. 合并遮罩（相乘）************
                half finalMask = maskValue * mask2Value;

                // ************ 8. 最终颜色与透明度 ************
                // 颜色：去饱和后的颜色 * 材质主色 * 整体强度 _qd * 顶点颜色
                half3 finalColor = desaturatedColor * _Color.rgb * _qd * input.color.rgb;
                // 透明度：主纹理 alpha * 材质 alpha * opacity * 遮罩 * 顶点颜色 alpha
                half finalAlpha = mainColor.a * _Color.a * _opacity * finalMask * input.color.a;

                // ************ 9. UI 裁剪矩形（如果启用）************
                #ifdef UNITY_UI_CLIP_RECT
                    float2 inMask = float2(
                        step(_ClipRect.x, input.worldPosition.x) * step(input.worldPosition.x, _ClipRect.z),
                        step(_ClipRect.y, input.worldPosition.y) * step(input.worldPosition.y, _ClipRect.w)
                    );
                    finalAlpha *= (inMask.x * inMask.y);
                #endif

                // 返回结果（透明混合由 Blend 指令自动处理）
                return half4(finalColor, finalAlpha);
            }
            ENDHLSL
        }
    }

    // 后备 Shader（确保兼容性）
    Fallback "Universal Render Pipeline/Unlit"
}