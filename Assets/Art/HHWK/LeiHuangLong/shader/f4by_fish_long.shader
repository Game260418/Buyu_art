Shader "F4BY/Fish_Long" {
	Properties {
		_Color ("zhu_color", Vector) = (0.3294118,0.3294118,0.3294118,1)
		_zhu_tex ("zhu_tex", 2D) = "white" {}
		_zhu_01 ("zhu_01", Range(-1, 1)) = -0.04
		_met ("met", Range(0, 1)) = 0.995
		_gls ("gls", Range(0, 1)) = 0.57
		_guang ("guang", Range(0, 1)) = 0.097
		_bian_cl ("bian_cl", Vector) = (0.04705882,0.07058824,0.5372549,1)
		_bian_01 ("bian_01", Range(0, 5)) = 1.32
		_bian_02 ("bian_02", Range(-20, 30)) = -6.2
		_nmtex ("nmtex", 2D) = "bump" {}
		_samplerCube ("cube", Cube) = "white" {}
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
        LOD 300

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.5

            // URP 多光源、阴影、雾效关键字
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile _ _SHADOWS_SOFT
            #pragma multi_compile_fog

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"

            // ----------------------------------------------
            // 纹理声明
            TEXTURE2D(_zhu_tex);    SAMPLER(sampler_zhu_tex);
            TEXTURE2D(_nmtex);      SAMPLER(sampler_nmtex);
            TEXTURECUBE(_samplerCube); SAMPLER(sampler_samplerCube);

            // ----------------------------------------------
            // 材质属性 CBUFFER（SRP Batcher 兼容）
            CBUFFER_START(UnityPerMaterial)
                float4 _Color;
                float4 _zhu_tex_ST;
                float4 _nmtex_ST;
                float _zhu_01;
                float _met;
                float _gls;
                float _guang;
                float4 _bian_cl;
                float _bian_01;
                float _bian_02;
            CBUFFER_END

            // ----------------------------------------------
            // 顶点输入输出结构
            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float4 tangentOS : TANGENT;
                float2 uv : TEXCOORD0;
            };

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

                // 顶点位置变换
                VertexPositionInputs posInput = GetVertexPositionInputs(input.positionOS.xyz);
                output.positionCS = posInput.positionCS;
                output.positionWS = posInput.positionWS;

                // 法线、切线变换到世界空间
                VertexNormalInputs normalInput = GetVertexNormalInputs(input.normalOS, input.tangentOS);
                output.normalWS = normalInput.normalWS;
                output.tangentWS = normalInput.tangentWS;
                output.bitangentWS = normalInput.bitangentWS;

                // UV 传递（应用 Tiling/Offset）
                output.uv = TRANSFORM_TEX(input.uv, _zhu_tex);

                // 阴影坐标
                output.shadowCoord = GetShadowCoord(posInput);

                // 雾效系数
                output.fogFactor = ComputeFogFactor(posInput.positionCS.z);

                return output;
            }

            // ==========================================
            // 片段着色器
            // ==========================================
            half4 frag(Varyings input) : SV_Target
            {
                // ---------- 1. 法线贴图采样与转换 ----------
                float4 normalTex = SAMPLE_TEXTURE2D(_nmtex, sampler_nmtex, input.uv);
                float3 tangentNormal = UnpackNormal(normalTex);
                // 构建 TBN 矩阵（切线空间 -> 世界空间）
                float3x3 TBN = float3x3(input.tangentWS, input.bitangentWS, input.normalWS);
                float3 worldNormal = normalize(mul(tangentNormal, TBN));

                // ---------- 2. 主纹理采样 ----------
                half4 albedo = SAMPLE_TEXTURE2D(_zhu_tex, sampler_zhu_tex, input.uv) * _Color;

                // ---------- 3. 主光源光照计算 ----------
                Light mainLight = GetMainLight(input.shadowCoord);
                float3 lightDir = mainLight.direction;
                float3 lightColor = mainLight.color;
                float shadowAtten = mainLight.shadowAttenuation;

                // 漫反射系数（加 _zhu_01 亮度偏移）
                float NdotL = dot(worldNormal, lightDir);
                float diff = saturate(NdotL + _zhu_01);
                float3 diffuse = albedo.rgb * lightColor * diff * shadowAtten;

                // 高光（Blinn-Phong 简化，使用 _gls 光泽度和 _guang 强度）
                float3 viewDir = SafeNormalize(_WorldSpaceCameraPos - input.positionWS);
                float3 halfDir = normalize(lightDir + viewDir);
                float NdotH = saturate(dot(worldNormal, halfDir));
                float spec = pow(NdotH, _gls * 128) * _guang;
                float3 specular = spec * lightColor * shadowAtten;

                // ---------- 4. 环境光（球谐） + 基础反射 ----------
                float3 ambient = SampleSH(worldNormal) * albedo.rgb;

                // ---------- 5. 立方体反射（金属感由 _met 混合） ----------
                float3 reflectDir = reflect(-viewDir, worldNormal);
                float3 cubeReflect = SAMPLE_TEXTURECUBE(_samplerCube, sampler_samplerCube, reflectDir).rgb;
                float3 reflection = cubeReflect * _met;          // 金属度控制反射强度

                // ---------- 6. 边缘光（菲涅尔） ----------
                // 使用视角与法线夹角，公式: pow(1 - NdotV, exponent) * intensity * color
                float NdotV = saturate(dot(worldNormal, viewDir));
                // 注意 _bian_02 作为指数，可以为负数，取绝对值后再使用（原意可能是指数，范围-20~30，取正）
                float fresnelExp = max(0.01, _bian_02 + 10);      // 将可能的负值偏移到正数范围，实际可调
                float fresnel = pow(1.0 - NdotV, fresnelExp) * _bian_01;
                float3 rimColor = _bian_cl.rgb * fresnel;

                // ---------- 7. 合成最终颜色 ----------
                float3 finalColor = diffuse + specular + ambient + reflection + rimColor;

                // ---------- 8. 雾效 ----------
                finalColor = MixFog(finalColor, input.fogFactor);

                return half4(finalColor, albedo.a);
            }
            ENDHLSL
        }

        // ========== 阴影投射 Pass ==========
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

    Fallback "Universal Render Pipeline/Lit"
}