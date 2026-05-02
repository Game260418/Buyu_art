Shader "BokeGame/URP_Linear_Character" {
	Properties {
		[Toggle(_USEUNITYINDIRSPECULAR_ON)] _UseUnityIndirSpecular ("是否使用unity内置的cubemap", Float) = 1
		[Toggle(_USESSS_ON)] _UseSSS ("是否使用SSS", Float) = 1
		_TintColor ("baseColr", Vector) = (1,1,1,1)
		_MainTex ("RGB=BaseTex,A=Emission", 2D) = "white" {}
		_NormalTex ("法线贴图", 2D) = "bump" {}
		_MetalSmoothTex ("R粗糙度,G金属度,B=AO,A=SSS", 2D) = "white" {}
		[Header(Rough Metal Control)] _AOIntensity ("AO强度", Range(0, 1)) = 1
		_Metalness ("金属度", Range(0, 1)) = 1
		_Roughness ("粗糙度", Range(0, 1)) = 1
		[Header(Light Control)] _DirLightColor ("平行光颜色", Vector) = (1,1,1,0)
		_SpecularColor ("高光颜色", Vector) = (1,1,1,0)
		_DirLightExposure ("平行光亮度", Range(0, 10)) = 0.8
		_EnvExposure ("环境光强度", Range(0, 10)) = 0.96
		_SHExposure ("SH亮度(烘焙lightmap后失效)", Range(0, 10)) = 0.53
		_LightMapExposure ("LightMap亮度", Range(0, 10)) = 1
		[Header(IndirSpecular)] _IndirCubeMap ("IndirCubeMap", Cube) = "black" {}
		_IndirIntensity ("IndirIntensity", Range(0, 1)) = 1
		_RotateAngle ("RotateAngle", Float) = 0
		_IndirColor ("IndirColor", Vector) = (1,1,1,1)
		[Header(SSS Control)] _SkinSSSfresnelMask ("皮肤菲尼尔", Range(0, 1)) = 0.128
		_SkinSSSTransmission ("SSS强度", Range(0, 1)) = 0.866
		_SkinSSSScatterColor ("SSS颜色", Vector) = (1,0.3161765,0.3161765,0)
		[Header(Shadow Control)] _ShadowDarkness ("阴影深浅", Range(0, 1)) = 0
		_ShadowCol ("阴影颜色", Vector) = (0,0,0,0)
		[HDR] _EmissionCol ("自发光颜色", Vector) = (0.448,0.591,0.662,0)
		_EmissionExposure ("自发光亮度", Float) = 1
		[Header(Advanced Control (Ask TA About This))] _PunctualLightSpecularExposure ("高光亮度", Range(0, 10)) = 1
		_PointLightExposure ("点光亮度", Range(0, 10)) = 1
		_CosMin ("暗部曝光", Range(0.01, 0.95)) = 0.01
		_envBDRFFactor ("高光色泽度", Range(-1, 1)) = 0.58
		_DarkCornerColor ("DarkCornerColor", Vector) = (0,0,0,0)
		[Header(Surface)] _SurfaceTex ("SurfaceTex", 2D) = "black" {}
		_SurfaceSpeed ("SurfaceSpeed", Range(0, 1)) = 0.5
		_SurfaceAlpha ("SurfaceAlpha", Range(0, 1)) = 0.5
		_SurfaceBlend ("SurfaceBlend", Range(0, 1)) = 0.5
		[Header(Dissolve)] [Toggle(_DISSOLVE_ON)] _DISSOLVE_ON ("_DISSOLVE_ON", Float) = 0
		_DissolveTex ("溶解贴图", 2D) = "white" {}
		_DissAmount ("_DissAmount", Range(0, 1)) = 0
		_DissolveSpread ("溶解扩散值", Range(0.001, 1)) = 0.11
		_EdgeColor ("溶解边缘颜色", Vector) = (0.5019608,0.5019608,0.5019608,0)
		_EdgeWidth ("溶解边缘宽度", Range(0.001, 2)) = 0.5
		_EdgeIntensity ("溶解颜色强度", Float) = 10
		[Toggle(_CLIP_HIDE)] _CLIP_HIDE ("开启Clip渐隐", Float) = 0
		_AlphaClip ("Clip强度", Range(0, 1)) = 1
		[HideInInspector] _OverlayColor ("叠加的颜色（做受击效果的）", Vector) = (0,0,0,0)
	}
	//DummyShaderTextExporter
	SubShader
    {
        // URP 标准标签
        Tags
        {
            "RenderType" = "Opaque"
            "Queue" = "Geometry"
            "RenderPipeline" = "UniversalPipeline"
        }

        LOD 200

        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            // ----------------------------------------------
            // 1. 声明 Shader 变体（对应 Inspector 中的 Toggle）
            // ----------------------------------------------
            #pragma shader_feature _USEUNITYINDIRSPECULAR_ON
            #pragma shader_feature _USESSS_ON
            #pragma shader_feature _DISSOLVE_ON
            #pragma shader_feature _CLIP_HIDE

            // ----------------------------------------------
            // 2. 包含 URP 核心库
            // ----------------------------------------------
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            // ----------------------------------------------
            // 3. 纹理与采样器声明（SRP Batcher 兼容）
            // ----------------------------------------------
            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            TEXTURE2D(_NormalTex);
            SAMPLER(sampler_NormalTex);
            TEXTURE2D(_MetalSmoothTex);
            SAMPLER(sampler_MetalSmoothTex);
            TEXTURE2D(_DissolveTex);
            SAMPLER(sampler_DissolveTex);
            TEXTURECUBE(_IndirCubeMap);
            SAMPLER(sampler_IndirCubeMap);

            // ----------------------------------------------
            // 4. CBUFFER：材质属性（SRP Batcher 兼容必须）
            // ----------------------------------------------
            CBUFFER_START(UnityPerMaterial)
                float4 _MainTex_ST;
                float4 _NormalTex_ST;
                float4 _MetalSmoothTex_ST;
                float4 _DissolveTex_ST;
                float4 _TintColor;
                float _AOIntensity;
                float _Metalness;
                float _Roughness;
                float4 _DirLightColor;
                float4 _SpecularColor;
                float _DirLightExposure;
                float _EnvExposure;
                float _SHExposure;
                float _IndirIntensity;
                float _RotateAngle;
                float4 _IndirColor;
                float _SkinSSSfresnelMask;
                float _SkinSSSTransmission;
                float4 _SkinSSSScatterColor;
                float _ShadowDarkness;
                float4 _ShadowCol;
                float4 _EmissionCol;
                float _EmissionExposure;
                float _PunctualLightSpecularExposure;
                float _CosMin;
                float _SurfaceSpeed;
                float _SurfaceAlpha;
                float _SurfaceBlend;
                float _DissAmount;
                float _DissolveSpread;
                float4 _EdgeColor;
                float _EdgeWidth;
                float _EdgeIntensity;
                float _AlphaClip;
                float4 _OverlayColor;
            CBUFFER_END

            // ----------------------------------------------
            // 5. 顶点着色器输入结构
            // ----------------------------------------------
            struct Attributes
            {
                float4 positionOS : POSITION; // 模型空间坐标
                float2 uv : TEXCOORD0;        // UV
                float3 normalOS : NORMAL;     // 模型空间法线
                float4 tangentOS : TANGENT;   // 模型空间切线（w用于副切线方向）
            };

            // ----------------------------------------------
            // 6. 顶点着色器输出结构（片元着色器输入）
            // ----------------------------------------------
            struct Varyings
            {
                float4 positionHCS : SV_POSITION; // 裁剪空间坐标
                float2 uv : TEXCOORD0;            // UV
                float3 worldPos : TEXCOORD1;      // 世界空间位置
                float3 normalWS : TEXCOORD2;      // 世界空间法线
                float3 tangentWS : TEXCOORD3;     // 世界空间切线
                float3 bitangentWS : TEXCOORD4;   // 世界空间副切线
            };

            // ----------------------------------------------
            // 7. 顶点着色器
            // ----------------------------------------------
            Varyings vert(Attributes input)
            {
                Varyings output;

                // (1) 模型空间 -> 裁剪空间（URP 标准做法）
                output.positionHCS = TransformObjectToHClip(input.positionOS.xyz);

                // (2) 传递 UV（应用平铺与偏移）
                output.uv = TRANSFORM_TEX(input.uv, _MainTex);

                // (3) 模型空间 -> 世界空间（位置、法线、切线）
                output.worldPos = TransformObjectToWorld(input.positionOS.xyz);
                output.normalWS = TransformObjectToWorldNormal(input.normalOS);
                output.tangentWS = TransformObjectToWorldDir(input.tangentOS.xyz);

                // (4) 计算副切线（Bitangent）
                output.bitangentWS = cross(output.normalWS, output.tangentWS) * input.tangentOS.w;

                return output;
            }

            // ----------------------------------------------
            // 8. 片元着色器（核心逻辑）
            // ----------------------------------------------
            half4 frag(Varyings input) : SV_Target
            {
                // ==========================================
                // 步骤 1: 准备基础数据与归一化
                // ==========================================
                float2 uv = input.uv;
                float3 worldPos = input.worldPos;
                float3 normalWS = normalize(input.normalWS);
                float3 tangentWS = normalize(input.tangentWS);
                float3 bitangentWS = normalize(input.bitangentWS);

                // 构建 TBN 矩阵（用于将法线贴图从切线空间转世界空间）
                float3x3 TBN = float3x3(tangentWS, bitangentWS, normalWS);

                // ==========================================
                // 步骤 2: 采样所有贴图
                // ==========================================
                
                // (1) 主纹理：RGB=基础颜色, A=自发光遮罩
                half4 mainTex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, uv);
                half3 baseColor = mainTex.rgb * _TintColor.rgb;
                half emissionMask = mainTex.a;

                // (2) 法线贴图：解包并转世界空间
                half3 normalTS = UnpackNormal(SAMPLE_TEXTURE2D(_NormalTex, sampler_NormalTex, uv));
                half3 normalWS_final = normalize(mul(normalTS, TBN));

                // (3) 金属粗糙度贴图：R=粗糙度, G=金属度, B=AO, A=SSS遮罩
                half4 metalTex = SAMPLE_TEXTURE2D(_MetalSmoothTex, sampler_MetalSmoothTex, uv);
                half roughness = saturate(metalTex.r * _Roughness);
                half metalness = saturate(metalTex.g * _Metalness);
                half ao = saturate(metalTex.b * _AOIntensity);
                half sssMask = metalTex.a;

                // ==========================================
                // 步骤 3: 溶解效果 (DISSOLVE_ON)
                // ==========================================
                #ifdef _DISSOLVE_ON
                    half dissolveVal = SAMPLE_TEXTURE2D(_DissolveTex, sampler_DissolveTex, uv).r;
                    // 若溶解值小于阈值，丢弃像素
                    if (dissolveVal < _DissAmount)
                        discard;
                    
                    // 计算边缘发光区域
                    half edgeThreshold = _DissAmount + _DissolveSpread * _EdgeWidth;
                    half edgeFactor = smoothstep(_DissAmount, edgeThreshold, dissolveVal);
                    edgeFactor = 1 - edgeFactor; // 边缘处为1
                #endif

                // ==========================================
                // 步骤 4: Clip 渐隐 (CLIP_HIDE)
                // ==========================================
                #ifdef _CLIP_HIDE
                    if (mainTex.a < _AlphaClip)
                        discard;
                #endif

                // ==========================================
                // 步骤 5: 光照计算 (主光源)
                // ==========================================
                
                // 获取 URP 主光源
                Light mainLight = GetMainLight();
                float3 lightDir = normalize(mainLight.direction);
                float3 viewDir = normalize(_WorldSpaceCameraPos - worldPos);
                float3 halfDir = normalize(lightDir + viewDir);

                // 基础点积
                half NdotL = saturate(dot(normalWS_final, lightDir));
                half NdotH = saturate(dot(normalWS_final, halfDir));
                half NdotV = saturate(dot(normalWS_final, viewDir));

                // 暗部曝光控制 (_CosMin)
                NdotL = max(NdotL, _CosMin);

                // (1) 漫反射
                half3 diffuse = baseColor * mainLight.color * _DirLightColor.rgb * _DirLightExposure * NdotL;

                // (2) 高光 (简化 PBR)
                half3 specCol = lerp(_SpecularColor.rgb, baseColor, metalness);
                half roughness2 = roughness * roughness;
                // 简化 GGX
                half D = roughness2 / (pow(NdotH * NdotH * (roughness2 - 1) + 1, 2) * 3.14159 + 0.0001);
                half3 specular = specCol * mainLight.color * D * _PunctualLightSpecularExposure;

                // ==========================================
                // 步骤 6: SSS 次表面散射 (USESSS_ON)
                // ==========================================
                #ifdef _USESSS_ON
                    half VdotN = 1 - NdotV;
                    half fresnel = pow(VdotN, 2) * _SkinSSSfresnelMask;
                    half sssStrength = sssMask * _SkinSSSTransmission * fresnel;
                    half3 sssColor = _SkinSSSScatterColor.rgb * mainLight.color * sssStrength;
                    diffuse += sssColor;
                #endif

                // ==========================================
                // 步骤 7: 环境光与间接高光
                // ==========================================
                
                // (1) 环境光 (SH)
                half3 envSH = SampleSH(normalWS_final) * _SHExposure * _EnvExposure;
                half3 ambient = baseColor * envSH * ao;

                // (2) 间接高光 (CubeMap 或 Unity 内置)
                half3 reflectDir = reflect(-viewDir, normalWS_final);
                half3 indirSpec = 0;
                
                #ifdef _USEUNITYINDIRSPECULAR_ON
                    // 使用 Unity 内置环境反射
                    indirSpec = GlossyEnvironmentReflection(reflectDir, roughness, 1).rgb;
                #else
                    // 使用自定义 CubeMap (带旋转)
                    half rad = radians(_RotateAngle);
                    half cosA = cos(rad);
                    half sinA = sin(rad);
                    half3 rotatedRefl = half3(
                        reflectDir.x * cosA + reflectDir.z * sinA,
                        reflectDir.y,
                        -reflectDir.x * sinA + reflectDir.z * cosA
                    );
                    indirSpec = SAMPLE_TEXTURECUBE(_IndirCubeMap, sampler_IndirCubeMap, rotatedRefl).rgb;
                #endif
                
                indirSpec *= _IndirColor.rgb * _IndirIntensity * _EnvExposure;
                indirSpec *= lerp(0.04, 1, metalness) * (1 - roughness);

                // ==========================================
                // 步骤 8: 自发光
                // ==========================================
                half3 emission = _EmissionCol.rgb * emissionMask * _EmissionExposure;

                // ==========================================
                // 步骤 9: 阴影颜色控制
                // ==========================================
                half shadowFactor = 1 - _ShadowDarkness;
                diffuse *= shadowFactor;
                half3 shadowColor = _ShadowCol.rgb * _ShadowDarkness * (1 - NdotL);
                diffuse += shadowColor;

                // ==========================================
                // 步骤 10: 最终颜色组合
                // ==========================================
                half3 finalColor = diffuse + specular + ambient + indirSpec + emission;

                // 叠加溶解边缘光
                #ifdef _DISSOLVE_ON
                    half3 edgeCol = _EdgeColor.rgb * _EdgeIntensity * edgeFactor;
                    finalColor += edgeCol;
                #endif

                // 叠加受击颜色
                finalColor += _OverlayColor.rgb;

                // 返回最终结果
                return half4(finalColor, 1);
            }
            ENDHLSL
        }
    }
    FallBack "Hidden/Universal Render Pipeline/FallbackError"
}