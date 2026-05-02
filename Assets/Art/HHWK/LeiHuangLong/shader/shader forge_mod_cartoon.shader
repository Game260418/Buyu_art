Shader "Shader Forge/Mod_cartoon" {
	Properties {
		_zhuse01 ("zhuse01", 2D) = "white" {}
		_zhuse02 ("zhuse02", 2D) = "white" {}
		_faxian ("faxian", 2D) = "bump" {}
		_Color ("Color", Vector) = (0.5,0.5,0.5,1)
		_guang ("guang", Range(-1, 1)) = 0
        _NormalStrength ("法线强度", Range(0, 2)) = 1
	}
	//DummyShaderTextExporter
	SubShader
    {
        Tags
        {
            "RenderType" = "Opaque"
            "Queue" = "Geometry"
            "RenderPipeline" = "UniversalPipeline"
        }
        LOD 200

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.5

            // 多光源与阴影支持
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile _ _SHADOWS_SOFT
            #pragma multi_compile_fog

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"

            // ----------------------------------------------
            // 纹理声明
            TEXTURE2D(_zhuse01);    SAMPLER(sampler_zhuse01);
            TEXTURE2D(_zhuse02);    SAMPLER(sampler_zhuse02);
            TEXTURE2D(_faxian);     SAMPLER(sampler_faxian);

            // ----------------------------------------------
            // 材质属性 CBUFFER
            CBUFFER_START(UnityPerMaterial)
                float4 _zhuse01_ST;
                float4 _zhuse02_ST;
                float4 _faxian_ST;
                float4 _Color;
                float _guang;
                float _NormalStrength;
            CBUFFER_END

            // ----------------------------------------------
            // 顶点输入结构
            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float4 tangentOS : TANGENT;     // 切线（法线贴图必需）
                float2 uv : TEXCOORD0;
            };

            // ----------------------------------------------
            // 顶点输出结构
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 positionWS : TEXCOORD1;
                float3 normalWS : TEXCOORD2;
                float3 tangentWS : TEXCOORD3;
                float3 bitangentWS : TEXCOORD4;
                float4 shadowCoord : TEXCOORD5;
                float fogFactor : TEXCOORD6;
            };

            // ==========================================
            // 顶点着色器
            // ==========================================
            Varyings vert(Attributes input)
            {
                Varyings output;

                // 顶点变换
                VertexPositionInputs posInput = GetVertexPositionInputs(input.positionOS.xyz);
                output.positionCS = posInput.positionCS;
                output.positionWS = posInput.positionWS;

                // 法线、切线变换到世界空间
                VertexNormalInputs normalInput = GetVertexNormalInputs(input.normalOS, input.tangentOS);
                output.normalWS = normalInput.normalWS;
                output.tangentWS = normalInput.tangentWS;
                output.bitangentWS = normalInput.bitangentWS;

                // UV 传递（应用缩放平铺）
                output.uv = TRANSFORM_TEX(input.uv, _zhuse01);

                // 阴影坐标
                output.shadowCoord = GetShadowCoord(posInput);

                // 雾效系数
                output.fogFactor = ComputeFogFactor(posInput.positionCS.z);

                return output;
            }

            // ==========================================
            // 片段着色器（卡通光照核心）
            // ==========================================
            half4 frag(Varyings input) : SV_Target
            {
                // ---------- 1. 法线贴图采样与转换 ----------
                float4 normalTex = SAMPLE_TEXTURE2D(_faxian, sampler_faxian, input.uv);
                float3 tangentNormal = UnpackNormal(normalTex);
                tangentNormal.xy *= _NormalStrength;           // 应用法线强度
                tangentNormal.z = sqrt(1.0 - saturate(dot(tangentNormal.xy, tangentNormal.xy)));

                // 构建 TBN 矩阵并将法线从切线空间转到世界空间
                float3x3 TBN = float3x3(input.tangentWS, input.bitangentWS, input.normalWS);
                float3 worldNormal = normalize(mul(tangentNormal, TBN));

                // ---------- 2. 获取主光源信息 ----------
                Light mainLight = GetMainLight(input.shadowCoord);
                float3 lightDir = mainLight.direction;
                float3 lightColor = mainLight.color;
                float shadowAtten = mainLight.shadowAttenuation;

                // ---------- 3. 漫反射系数计算（卡通阶梯） ----------
                float NdotL = dot(worldNormal, lightDir);
                // 应用 _guang 偏移（负值降低亮度，正值提高）
                float diff = saturate(NdotL + _guang);

                // 卡通硬边缘：划分为三个灰度阶梯（可根据需要调节）
                float step1 = 0.33;
                float step2 = 0.66;
                float ramp;
                if (diff < step1)
                    ramp = 0.2;      // 暗部
                else if (diff < step2)
                    ramp = 0.6;      // 中间调
                else
                    ramp = 1.0;      // 亮部

                // ---------- 4. 纹理采样与混合 ----------
                half4 brightTex = SAMPLE_TEXTURE2D(_zhuse01, sampler_zhuse01, input.uv);
                half4 darkTex   = SAMPLE_TEXTURE2D(_zhuse02, sampler_zhuse02, input.uv);
                // 根据 ramp 值在亮部纹理和暗部纹理之间插值（ramp=1 全亮，ramp=0.2 全暗）
                half4 albedo = lerp(darkTex, brightTex, ramp) * _Color;

                // ---------- 5. 漫反射光照颜色 ----------
                // 漫反射强度 = ramp（阶梯值）* 阴影衰减
                float intensity = ramp * shadowAtten;
                half3 diffuse = albedo.rgb * lightColor * intensity;

                // ---------- 6. 环境光（球谐） ----------
                half3 ambient = SampleSH(worldNormal) * albedo.rgb;

                // ---------- 7. 最终颜色合成 ----------
                half3 finalColor = diffuse + ambient;

                // ---------- 8. 应用雾效 ----------
                finalColor = MixFog(finalColor, input.fogFactor);

                return half4(finalColor, albedo.a);
            }
            ENDHLSL
        }

        // ========== 阴影投射 Pass（让物体能正确投射阴影） ==========
        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.5
            #pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;
                output.positionCS = TransformWorldToHClip(TransformObjectToWorld(input.positionOS.xyz));
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                return 0;
            }
            ENDHLSL
        }
    }

    // 后备 Shader（确保兼容）
    Fallback "Universal Render Pipeline/Lit"
}