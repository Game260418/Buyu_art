Shader "SkinIce_URP" {
	Properties {
		[Header(Main and Grabpass)] _MainTex ("Main Map (RGB)", 2D) = "white" {}
		[Toggle(_VERTEXOFFSETNOISE_ON)] _VertexOffsetNoise ("VertexOffsetNoise", Float) = 0
		_VertexOffsetIntensity ("_VertexOffsetIntensity", Range(0, 200)) = 44.6
		[Header(Parallax)] _Parallax ("Parallax", Range(0, 0.5)) = 0.329
		_HeightMap ("Height Map(R) Cilp Map(R) Parallax Map(R)", 2D) = "white" {}
		[Normal] _Normal ("Normal Map", 2D) = "bump" {}
		[Header(Texture)] _Tint ("Main Map Color", Vector) = (1,1,0,1)
		_ColorTop ("Top Col", Vector) = (0,1,1,1)
		_ColorBottom ("Bottom Col", Vector) = (0,1,0,1)
		_GradientOffset ("GradientOffset", Range(-1, 1)) = 0.35
		_Scale ("Main Texture Scale", Range(0, 10)) = 4.58
		_Brightness ("Main Map Color Brigthness", Range(0, 5)) = 0.62
		[Header(Spec and Rim)] _SpecSize ("Specular Size", Range(0.2, 3)) = 0.488
		_RimPower ("Rimpower", Range(0, 5)) = 2.1
		_SoftRimColor ("SoftRim Color", Vector) = (0,0,0,1)
		_HardRimColor ("HardRim Color", Vector) = (0,0,0,1)
		_ClipOffset ("ClipOffset", Range(0, 1)) = 0
		_GradientMaskMap ("GradientMaskMap", 2D) = "white" {}
	}
	//DummyShaderTextExporter
	SubShader
    {
        // URP 冰冻透明效果专用标签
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
            // 透明效果渲染状态
            Cull Back
            ZWrite Off
            Blend SrcAlpha OneMinusSrcAlpha

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma shader_feature _VERTEXOFFSETNOISE_ON

            // 包含 URP 核心库和光照库
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            // ----------------------------------------------
            // 纹理与采样器声明（SRP Batcher 兼容）
            // ----------------------------------------------
            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            TEXTURE2D(_HeightMap);
            SAMPLER(sampler_HeightMap);
            TEXTURE2D(_Normal);
            SAMPLER(sampler_Normal);
            TEXTURE2D(_GradientMaskMap);
            SAMPLER(sampler_GradientMaskMap);

            // ----------------------------------------------
            // CBUFFER：材质属性（SRP Batcher 兼容必须）
            // ----------------------------------------------
            CBUFFER_START(UnityPerMaterial)
                float4 _MainTex_ST;
                float4 _HeightMap_ST;
                float4 _Normal_ST;
                float4 _GradientMaskMap_ST;
                float _VertexOffsetIntensity;
                float _Parallax;
                float4 _Tint;
                float4 _ColorTop;
                float4 _ColorBottom;
                float _GradientOffset;
                float _Scale;
                float _Brightness;
                float _SpecSize;
                float _RimPower;
                float4 _SoftRimColor;
                float4 _HardRimColor;
                float _ClipOffset;
            CBUFFER_END

            // ----------------------------------------------
            // 顶点着色器输入结构
            // ----------------------------------------------
            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
                float3 normalOS : NORMAL;
                float4 tangentOS : TANGENT;
            };

            // ----------------------------------------------
            // 顶点着色器输出结构
            // ----------------------------------------------
            struct Varyings
            {
                float4 positionHCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 worldPos : TEXCOORD1;
                float3 normalWS : TEXCOORD2;
                float3 tangentWS : TEXCOORD3;
                float3 bitangentWS : TEXCOORD4;
                float3 viewDirTS : TEXCOORD5;
            };

            // ----------------------------------------------
            // 简单噪声函数（用于顶点偏移）
            // ----------------------------------------------
            float SimpleNoise(float2 uv)
            {
                return frac(sin(dot(uv, float2(12.9898, 78.233))) * 43758.5453);
            }

            // ----------------------------------------------
            // 视差映射 UV 偏移函数
            // ----------------------------------------------
            float2 ParallaxOffset(float2 uv, float3 viewDirTS)
            {
                // 采样高度图，反转高度（因为高度图通常白色是凸起）
                float height = SAMPLE_TEXTURE2D(_HeightMap, sampler_HeightMap, uv).r;
                height = 1 - height;
                
                // 计算视差偏移：视角方向的 XY 分量 * 高度 * 强度
                float2 offset = viewDirTS.xy * height * _Parallax;
                return uv - offset;
            }

            // ----------------------------------------------
            // 顶点着色器
            // ----------------------------------------------
            Varyings vert(Attributes input)
            {
                Varyings output;
                float3 positionOS = input.positionOS.xyz;

                // ==========================================
                // 1. 顶点噪声偏移（如果开启）
                // ==========================================
                #ifdef _VERTEXOFFSETNOISE_ON
                    // 用 UV 生成简单噪声
                    float noise = SimpleNoise(input.uv * _Scale);
                    // 沿法线方向偏移顶点
                    positionOS += input.normalOS * noise * _VertexOffsetIntensity * 0.001;
                #endif

                // ==========================================
                // 2. 空间转换
                // ==========================================
                // 模型空间 -> 裁剪空间
                output.positionHCS = TransformObjectToHClip(positionOS);
                // 模型空间 -> 世界空间
                output.worldPos = TransformObjectToWorld(positionOS);
                // 法线、切线、副切线转换到世界空间
                output.normalWS = normalize(TransformObjectToWorldNormal(input.normalOS));
                output.tangentWS = normalize(TransformObjectToWorldDir(input.tangentOS.xyz));
                output.bitangentWS = cross(output.normalWS, output.tangentWS) * input.tangentOS.w;

                // ==========================================
                // 3. 计算切线空间的视角方向（用于视差）
                // ==========================================
                float3 viewDirWS = normalize(_WorldSpaceCameraPos - output.worldPos);
                // 世界空间 -> 切线空间
                output.viewDirTS = float3(
                    dot(viewDirWS, output.tangentWS),
                    dot(viewDirWS, output.bitangentWS),
                    dot(viewDirWS, output.normalWS)
                );

                // ==========================================
                // 4. 传递 UV（应用缩放）
                // ==========================================
                output.uv = TRANSFORM_TEX(input.uv, _MainTex) * _Scale;

                return output;
            }

            // ----------------------------------------------
            // 片元着色器（冰冻效果核心逻辑）
            // ----------------------------------------------
            half4 frag(Varyings input) : SV_Target
            {
                // ==========================================
                // 1. 准备基础数据
                // ==========================================
                float2 uv = input.uv;
                float3 worldPos = input.worldPos;
                float3 normalWS = normalize(input.normalWS);
                float3 tangentWS = normalize(input.tangentWS);
                float3 bitangentWS = normalize(input.bitangentWS);
                float3 viewDirWS = normalize(_WorldSpaceCameraPos - worldPos);
                float3 viewDirTS = normalize(input.viewDirTS);

                // ==========================================
                // 2. 视差映射偏移 UV
                // ==========================================
                float2 parallaxUV = ParallaxOffset(uv, viewDirTS);

                // ==========================================
                // 3. 采样所有纹理
                // ==========================================
                half4 mainTex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, parallaxUV);
                half4 heightMap = SAMPLE_TEXTURE2D(_HeightMap, sampler_HeightMap, parallaxUV);
                half4 normalTex = SAMPLE_TEXTURE2D(_Normal, sampler_Normal, parallaxUV);
                half4 gradientMask = SAMPLE_TEXTURE2D(_GradientMaskMap, sampler_GradientMaskMap, parallaxUV);

                // ==========================================
                // 4. Clip 裁剪（用高度图 R 通道）
                // ==========================================
                if (heightMap.r < _ClipOffset)
                    discard;

                // ==========================================
                // 5. 法线贴图转换到世界空间
                // ==========================================
                half3 normalTS = UnpackNormal(normalTex);
                // 构建 TBN 矩阵
                float3x3 TBN = float3x3(tangentWS, bitangentWS, normalWS);
                // 切线空间 -> 世界空间
                half3 normalWS_final = normalize(mul(normalTS, TBN));

                // ==========================================
                // 6. 计算渐变颜色（Top -> Bottom）
                // ==========================================
                // 用模型空间 Y 坐标作为渐变因子（也可以用 UV Y）
                float gradientFactor = input.positionHCS.y * 0.5 + 0.5 + _GradientOffset;
                // 用渐变遮罩图调整
                gradientFactor *= gradientMask.r;
                // 插值 Top 和 Bottom 颜色
                half3 gradientColor = lerp(_ColorBottom.rgb, _ColorTop.rgb, saturate(gradientFactor));

                // ==========================================
                // 7. 计算主颜色
                // ==========================================
                half3 baseColor = mainTex.rgb * _Tint.rgb * gradientColor * _Brightness;

                // ==========================================
                // 8. 计算光照（主光源）
                // ==========================================
                Light mainLight = GetMainLight();
                float3 lightDir = normalize(mainLight.direction);
                float3 halfDir = normalize(lightDir + viewDirWS);

                // 漫反射
                half NdotL = saturate(dot(normalWS_final, lightDir));
                half3 diffuse = baseColor * mainLight.color * NdotL;

                // 高光（Blinn-Phong）
                half NdotH = saturate(dot(normalWS_final, halfDir));
                half specPower = exp2(_SpecSize * 10.0); // 转换为 Phong 指数
                half specular = pow(NdotH, specPower);
                half3 specColor = mainLight.color * specular;

                // ==========================================
                // 9. 计算边缘光（Soft + Hard）
                // ==========================================
                half NdotV = saturate(dot(normalWS_final, viewDirWS));
                half rimFactor = 1 - NdotV;
                
                // Soft Rim：柔和边缘
                half softRim = pow(rimFactor, _RimPower * 0.5);
                half3 softRimColor = _SoftRimColor.rgb * softRim;
                
                // Hard Rim：硬朗边缘
                half hardRim = pow(rimFactor, _RimPower * 2.0);
                half3 hardRimColor = _HardRimColor.rgb * hardRim;

                // ==========================================
                // 10. 组合最终颜色与透明度
                // ==========================================
                half3 finalColor = diffuse + specColor + softRimColor + hardRimColor;
                half finalAlpha = mainTex.a * _Tint.a * gradientMask.a;

                return half4(finalColor, finalAlpha);
            }
            ENDHLSL
        }
    }
    FallBack "Hidden/Universal Render Pipeline/FallbackError"
}