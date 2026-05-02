Shader "YH/DGS/Particles/Additive" {
	Properties {
		_TintColor ("Tint Color", Vector) = (0.5,0.5,0.5,0.5)
		_MainTex ("Particle Texture", 2D) = "white" {}
		_InvFade ("Soft Particles Factor", Range(0.01, 3)) = 1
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

            // 加法混合：SrcAlpha 源因子，One 目标因子（颜色叠加，变亮）
            Blend SrcAlpha One
            ZWrite Off
            Cull Off

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.5

            // 软粒子需要获取深度纹理
            #pragma multi_compile _ _SOFT_PARTICLES_ON
            #pragma multi_compile_fog

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"

            // ----------------------------------------------
            // 纹理声明
            TEXTURE2D(_MainTex);    SAMPLER(sampler_MainTex);

            // ----------------------------------------------
            // 材质属性 CBUFFER
            CBUFFER_START(UnityPerMaterial)
                float4 _TintColor;
                float4 _MainTex_ST;
                float _InvFade;
            CBUFFER_END

            // ----------------------------------------------
            // 顶点输入输出结构
            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;          // 顶点颜色（粒子系统常用）
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
                float fogFactor : TEXCOORD1;
                #ifdef _SOFT_PARTICLES_ON
                    float4 projPos : TEXCOORD2;
                #endif
            };

            // ==========================================
            // 顶点着色器
            // ==========================================
            Varyings vert(Attributes input)
            {
                Varyings output;

                // 顶点位置变换
                VertexPositionInputs posInput = GetVertexPositionInputs(input.positionOS.xyz);
                output.positionCS = posInput.positionCS;

                // UV 传递（应用缩放平铺）
                output.uv = TRANSFORM_TEX(input.uv, _MainTex);

                // 顶点颜色传递
                output.color = input.color;

                // 雾效系数
                output.fogFactor = ComputeFogFactor(posInput.positionCS.z);

                #ifdef _SOFT_PARTICLES_ON
                    // 屏幕空间位置，用于软粒子深度比较
                    output.projPos = ComputeScreenPos(output.positionCS);
                #endif

                return output;
            }

            // ==========================================
            // 片段着色器（加法混合、软粒子）
            // ==========================================
            half4 frag(Varyings input) : SV_Target
            {
                // 采样主纹理
                half4 mainTex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv);

                // 最终颜色 = 主纹理 × TintColor × 顶点颜色
                half4 finalColor = mainTex * _TintColor * input.color;

                // 软粒子：根据场景深度与粒子深度差值，减弱透明度（用于避免粒子与背景生硬穿插）
                #ifdef _SOFT_PARTICLES_ON
                    if (_InvFade > 0)
                    {
                        float2 screenUV = input.projPos.xy / input.projPos.w;
                        float depth = SampleSceneDepth(screenUV);
                        float sceneZ = LinearEyeDepth(depth, _ZBufferParams);
                        float partZ = input.projPos.w;
                        float diff = saturate((sceneZ - partZ) / _InvFade);
                        finalColor.a *= diff;
                    }
                #endif

                // 应用雾效（仅影响 RGB，加法混合模式下雾会使颜色变暗，一般可以接受）
                finalColor.rgb = MixFog(finalColor.rgb, input.fogFactor);

                return finalColor;
            }
            ENDHLSL
        }
    }

    Fallback "Universal Render Pipeline/Unlit"
}