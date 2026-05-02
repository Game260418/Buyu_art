Shader "Boke/FX/Effects_v2" {
	Properties {
		[HDR] _MainColor ("Color", Vector) = (1,1,1,1)
		_MainTex ("Main Tex", 2D) = "white" {}
		[Toggle] _MainTexViewUV ("Main Texture View UV", Float) = 0
		_MainTexViewSpaceTillingOffset ("Main Tex View Space Till Offset", Vector) = (0,0,1,1)
		_MaintexRotation ("Maintexture Rotation", Range(0, 360)) = 0
		[Toggle(_SECONDARYTEXTURE_ON)] _ScondaryTextureEnable ("Scondary Tex Enable", Float) = 0
		[HDR] _SecondaryColor ("Secondary Color", Vector) = (1,1,1,1)
		_SecondaryTexViewSpaceTillingOffset ("Secondary Tex View Space Till Offset", Vector) = (0,0,1,1)
		_SecondaryTex ("Secondary Texture", 2D) = "white" {}
		[Toggle] _SecondaryTexViewUV ("Main Texture View UV", Float) = 0
		_SecondarytexRotation ("Secondarytex Rotation", Range(0, 360)) = 0
		_LumIntensity ("Lum Intensity", Float) = 1
		_TextureSpeedDir ("xy:main zw:secondary speed", Vector) = (0,0,0,0)
		[Toggle(_DISORTION_ON)] _DisortionEnable ("Disortion Enable", Float) = 0
		_DisortionTex ("Disortion Texture", 2D) = "black" {}
		_DisortionParmsWarp ("xy:Disortion Intensity zw: speed", Vector) = (0,0,0,0)
		_Opacity ("Opacity", Range(0, 2)) = 0.5
		[Enum(Off,0,Hard,1,Soft,2)] _DissolveFun ("Dissolve Functions", Float) = 0
		[Enum(UV,0,Directional,1,Spread,2,Triple,3)] _DissolveMode ("Dissolve Mode", Float) = 0
		_DissolveTexture ("Dissolve Texture", 2D) = "white" {}
		_DissolveSpeed ("x,y speed", Vector) = (0,0,0,0)
		_DissolveThrehold ("Dissolve Threhold", Float) = 0.5
		_DissolveDir ("Dissolve Dir", Vector) = (0,1,0,0)
		[Toggle] _UseLocalTrans ("Use Local Trans", Float) = 0
		_DissolveEdgeWidth ("Dissolve Edge Width", Float) = 0.1
		[HDR] _EdgeColor ("Edge Color", Vector) = (1,1,1,1)
		_DslSmoothness ("Dissolve Smoothness", Range(0.01, 1)) = 0.1
		_WorldSpaceScale ("World Space Scale", Float) = 0.1
		_DissolveCenterUV ("Dissolve Center UV", Vector) = (0.5,0.5,0,0)
		[Toggle] _InnerOrOuter ("Inner Or Outer", Float) = 0
		_ConvertionTex ("Convertion Texture", 2D) = "black" {}
		_InnerOuterFireRange ("Inner Outer Fire Control", Float) = 0.5
		_FireSmokeRange ("Fire Smoke Range", Float) = 0.5
		[HDR] _InnerFireColor ("Inner Fire Color", Vector) = (1,0,0,1)
		[HDR] _OuterFireColor ("Outer Fire Color", Vector) = (1,1,0,1)
		[HDR] _SmokeColor ("Smoke Color", Vector) = (0,0,0,1)
		_FlowmapTex ("Flowmap Tex", 2D) = "white" {}
		[Toggle(_MASK_ENABLE)] _MaskEnable ("Mask Enable", Float) = 0
		[Toggle(_MASKROTATEWITHMAINTEXTURE)] _RotateWithMainTex ("Rotate With MainTex", Float) = 0
		_MaskTexture ("Mask Texture", 2D) = "white" {}
		[Toggle(_MASK_POLAR)] _MaskPolarEnable ("Mask Polar Enable", Float) = 0
		_MaskSpeed ("Mask Speed", Vector) = (0,0,0,0)
		_MaskScale ("Mask Scale", Float) = 1
		_MaskLength ("Mask Length", Float) = 1
		[Toggle(_RIM_ON)] _RimEnable ("Rim Enable", Float) = 0
		_NormalMap ("Normal Map", 2D) = "bump" {}
		_NormalScale ("Normal Scale", Range(0, 2)) = 1
		[HDR] _RimColor ("Rim Color", Vector) = (1,1,1,1)
		_RimPower ("Rim Power", Range(0.01, 5)) = 1
		_RimIntensity ("Rim Intensity", Range(0, 2)) = 1
		_RimOffsetXYZ ("Rim Offset XYZ", Vector) = (1,1,1,1)
		[Toggle] _InvertFresnel ("Invert Fresnel", Float) = 0
		[Toggle] _MultiSelfRim ("Multi Self Rim", Float) = 0
		[Toggle(_HEIGHTFOG)] _HeightFog ("Height Fog", Float) = 0
		[Toggle] _HeightFogDir ("Height Fog Direction", Float) = 0
		_HeightFogStartColor ("Height Fog Start Color", Vector) = (0,0,1,1)
		_HeightFogEndColor ("Height Fog End Color", Vector) = (0,1,1,0)
		_HeightFogDensity ("Height Fog Density", Float) = 1
		_HeightFogStart ("Height Fog Start", Float) = 30
		_HeightFogEnd ("Height Fog End", Float) = -10
		[Toggle(VERTEX_WAVE_ON)] _VertexNoiseEnable ("Vertex Noise Enable ", Float) = 0
		_VertexNoiseMap ("Vertex Noise Map", 2D) = "black" {}
		_VertexNoiseVector ("xy speed  zw strength", Vector) = (0,0,1,1)
		_VertexOffsetStrengh ("x y z dir strength", Vector) = (1,1,1,1)
		[Toggle] _VertexWaveWithNormal ("VertexWave With Normal", Float) = 0
		_VertexWaveNormalStrength ("_VertexWaveNormalStrength", Float) = 1
		_BlendMode ("Blend Mode", Float) = 0
		[Enum(UnityEngine.Rendering.BlendMode)] _SrcBlend ("Src Blend Mode", Float) = 5
		[Enum(UnityEngine.Rendering.BlendMode)] _DstBlend ("Dst Blend Mode", Float) = 10
		[Enum(Off,0,Front,1,Back,2)] _CullMode ("CullMode(Back时背面看不见，Off时双面可见)", Float) = 0
		[Enum(Off,0,On,1)] _ZWrite ("ZWrite(开启时，会写入深度)", Float) = 0
		_StencilRef ("StencilRef(模板测试时的参考值)", Float) = 0
		[Enum(UnityEngine.Rendering.CompareFunction)] _StencilComp ("StencilComp(模板测试的比较方法)", Float) = 0
		[Enum(UnityEngine.Rendering.StencilOp)] _StencilPassOp ("StenciPassOp(模板测试成功时的操作)", Float) = 0
		[Enum(UnityEngine.Rendering.StencilOp)] _StencilFailOp ("StenciFailOp(模板测试失败时的操作)", Float) = 0
		[HideInInspector] _QueueOffset ("Queue Offset", Float) = 0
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

        // 默认 Alpha 混合 (对应 SrcAlpha / OneMinusSrcAlpha)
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

            // 关键字声明
            #pragma shader_feature_local _SECONDARYTEXTURE_ON
            #pragma shader_feature_local _DISORTION_ON
            #pragma shader_feature_local _MASK_ENABLE
            #pragma shader_feature_local _MASK_POLAR
            #pragma shader_feature_local _MASKROTATEWITHMAINTEXTURE
            #pragma shader_feature_local _RIM_ON
            #pragma shader_feature_local _HEIGHTFOG
            #pragma shader_feature_local VERTEX_WAVE_ON

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            // ========== 纹理与采样器 ==========
            TEXTURE2D(_MainTex);                SAMPLER(sampler_MainTex);
            TEXTURE2D(_SecondaryTex);           SAMPLER(sampler_SecondaryTex);
            TEXTURE2D(_DisortionTex);           SAMPLER(sampler_DisortionTex);
            TEXTURE2D(_DissolveTexture);        SAMPLER(sampler_DissolveTexture);
            TEXTURE2D(_ConvertionTex);          SAMPLER(sampler_ConvertionTex);
            TEXTURE2D(_FlowmapTex);             SAMPLER(sampler_FlowmapTex);
            TEXTURE2D(_MaskTexture);            SAMPLER(sampler_MaskTexture);
            TEXTURE2D(_NormalMap);              SAMPLER(sampler_NormalMap);
            TEXTURE2D(_VertexNoiseMap);         SAMPLER(sampler_VertexNoiseMap);

            // ========== 材质属性常量缓冲区 (SRP Batcher 兼容) ==========
            CBUFFER_START(UnityPerMaterial)
                float4 _MainTex_ST, _MainTexViewSpaceTillingOffset;
                float4 _SecondaryTexViewSpaceTillingOffset;
                float4 _MainColor, _SecondaryColor;
                float4 _TextureSpeedDir;                    // xy: main speed, zw: secondary speed
                float  _MaintexRotation, _SecondarytexRotation;
                float  _LumIntensity, _Opacity;
                float4 _DisortionParmsWarp;                 // xy: intensity, zw: speed
                float  _DissolveFun, _DissolveMode, _DissolveThrehold;
                float4 _DissolveSpeed, _DissolveDir;
                float  _UseLocalTrans, _DissolveEdgeWidth, _DslSmoothness;
                float4 _EdgeColor, _DissolveCenterUV;
                float  _WorldSpaceScale, _InnerOrOuter, _InnerOuterFireRange, _FireSmokeRange;
                float4 _InnerFireColor, _OuterFireColor, _SmokeColor;
                float4 _MaskSpeed;
                float  _MaskScale, _MaskLength;
                float4 _RimColor, _RimOffsetXYZ;
                float  _NormalScale, _RimPower, _RimIntensity, _InvertFresnel, _MultiSelfRim;
                float4 _HeightFogStartColor, _HeightFogEndColor;
                float  _HeightFogDensity, _HeightFogStart, _HeightFogEnd, _HeightFogDir;
                float4 _VertexNoiseVector;                  // xy: speed, zw: strength
                float4 _VertexOffsetStrengh;
                float  _VertexWaveWithNormal, _VertexWaveNormalStrength;
                // ★ 修复点：补齐遗漏的两个 Toggle 属性
                float  _MainTexViewUV;
                float  _SecondaryTexViewUV;
            CBUFFER_END

            // ========== 结构体 ==========
            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv         : TEXCOORD0;
                float3 normalOS   : NORMAL;
                float4 tangentOS  : TANGENT;
                float4 color      : COLOR;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float4 uvPack     : TEXCOORD0;   // xy: mainUV, zw: secondaryUV
                float4 screenPos  : TEXCOORD1;   // 用于 View UV
                float3 positionWS : TEXCOORD2;
                float3 normalWS   : TEXCOORD3;
                float4 tangentWS  : TEXCOORD4;
                float4 color      : TEXCOORD5;
            };

            // ---------- UV 旋转 ----------
            float2 RotateUV(float2 uv, float angleDeg)
            {
                float rad = radians(angleDeg);
                float s = sin(rad), c = cos(rad);
                uv -= 0.5;
                float2 rotated = float2(uv.x * c - uv.y * s, uv.x * s + uv.y * c);
                return rotated + 0.5;
            }

            // ---------- 顶点着色器 ----------
            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                float3 positionOS = IN.positionOS.xyz;

                // 顶点噪声偏移
                #if defined(VERTEX_WAVE_ON)
                    float2 noiseUV = IN.uv + _VertexNoiseVector.xy * _Time.y;
                    float noise = SAMPLE_TEXTURE2D_LOD(_VertexNoiseMap, sampler_VertexNoiseMap, noiseUV, 0).r;
                    float3 offsetDir = _VertexOffsetStrengh.xyz;
                    #if defined(_VertexWaveWithNormal) && _VertexWaveWithNormal
                        offsetDir = IN.normalOS * _VertexWaveNormalStrength;
                    #endif
                    positionOS += offsetDir * noise * _VertexNoiseVector.w;
                #endif

                OUT.positionCS = TransformObjectToHClip(positionOS);
                OUT.positionWS = TransformObjectToWorld(positionOS);

                // 主纹理 UV
                float2 mainUV = IN.uv * _MainTex_ST.xy + _MainTex_ST.zw;
                mainUV += _TextureSpeedDir.xy * _Time.y;
                mainUV = RotateUV(mainUV, _MaintexRotation);
                OUT.uvPack.xy = mainUV;

                // 副纹理 UV (若启用)
                #if defined(_SECONDARYTEXTURE_ON)
                    float2 secUV = IN.uv * _MainTex_ST.xy + _MainTex_ST.zw; // 同样 Tiling
                    secUV += _TextureSpeedDir.zw * _Time.y;
                    secUV = RotateUV(secUV, _SecondarytexRotation);
                    OUT.uvPack.zw = secUV;
                #else
                    OUT.uvPack.zw = 0;
                #endif

                OUT.screenPos = ComputeScreenPos(OUT.positionCS);
                OUT.normalWS = TransformObjectToWorldNormal(IN.normalOS);
                OUT.tangentWS = float4(TransformObjectToWorldDir(IN.tangentOS.xyz), IN.tangentOS.w);
                OUT.color = IN.color;

                return OUT;
            }

            // ---------- 片元着色器 ----------
            float4 frag(Varyings IN) : SV_Target
            {
                float time = _Time.y;

                // ===== 主纹理 UV（View 或 顶点传递） =====
                float2 mainUV = IN.uvPack.xy;
                if (_MainTexViewUV > 0.5)   // ★ 现已声明
                {
                    float2 screenUV = IN.screenPos.xy / max(IN.screenPos.w, 0.001);
                    mainUV = screenUV * _MainTexViewSpaceTillingOffset.zw + _MainTexViewSpaceTillingOffset.xy;
                }

                // ===== 副纹理 UV =====
                float2 secUV = IN.uvPack.zw;
                #if defined(_SECONDARYTEXTURE_ON)
                    if (_SecondaryTexViewUV > 0.5)  // ★ 现已声明
                    {
                        float2 screenUV = IN.screenPos.xy / max(IN.screenPos.w, 0.001);
                        secUV = screenUV * _SecondaryTexViewSpaceTillingOffset.zw + _SecondaryTexViewSpaceTillingOffset.xy;
                    }
                #endif

                // ===== 扭曲偏移 =====
                #if defined(_DISORTION_ON)
                    float2 distortUV = IN.uv + _DisortionParmsWarp.zw * time;
                    float4 distort = SAMPLE_TEXTURE2D(_DisortionTex, sampler_DisortionTex, distortUV);
                    float2 distortDir = distort.rg * 2.0 - 1.0;
                    mainUV += distortDir * _DisortionParmsWarp.xy;
                    #if defined(_SECONDARYTEXTURE_ON)
                        secUV += distortDir * _DisortionParmsWarp.xy;
                    #endif
                #endif

                // ===== 采样主纹理并叠加副纹理 =====
                float4 mainTex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, mainUV);
                float4 color = mainTex * _MainColor;

                #if defined(_SECONDARYTEXTURE_ON)
                    float4 secTex = SAMPLE_TEXTURE2D(_SecondaryTex, sampler_SecondaryTex, secUV);
                    float4 secondaryColor = secTex * _SecondaryColor;
                    color.rgb += secondaryColor.rgb * _LumIntensity;
                #endif

                // ===== 溶解系统 =====
                float dissolveAlpha = 1.0;
                float edgeFactor = 0.0;

                if (_DissolveFun > 0.0) // Hard 或 Soft
                {
                    float dist = 0.0;
                    // 根据模式计算 dist
                    if (_DissolveMode < 0.5) // UV
                    {
                        float2 dissUV = IN.uv + _DissolveSpeed.xy * time;
                        dist = SAMPLE_TEXTURE2D(_DissolveTexture, sampler_DissolveTexture, dissUV).r;
                    }
                    else if (_DissolveMode < 1.5) // Directional
                    {
                        float3 coord = _UseLocalTrans > 0.5 ? float3(IN.uv, 0) : IN.positionWS;
                        dist = dot(coord, normalize(_DissolveDir)) + _DissolveSpeed.x * time;
                    }
                    else if (_DissolveMode < 2.5) // Spread
                    {
                        float2 center = _DissolveCenterUV.xy;
                        dist = length(IN.uv - center) * _WorldSpaceScale + _DissolveSpeed.x * time;
                    }
                    else // Triple (三角波示例)
                    {
                        float2 uv = IN.uv + _DissolveSpeed.xy * time;
                        dist = abs(frac(uv.x * 3.0) - 0.5) * 2.0;
                    }

                    // 阈值判断与边缘
                    float threshold = _DissolveThrehold;
                    if (_DissolveFun < 1.5) // Hard
                    {
                        dissolveAlpha = dist > threshold ? 1.0 : 0.0;
                        edgeFactor = smoothstep(threshold - _DissolveEdgeWidth, threshold + _DissolveEdgeWidth, dist);
                    }
                    else // Soft
                    {
                        float smoothVal = _DslSmoothness;
                        dissolveAlpha = smoothstep(threshold - smoothVal, threshold + smoothVal, dist);
                        edgeFactor = smoothstep(threshold - _DissolveEdgeWidth, threshold + _DissolveEdgeWidth, dist);
                    }
                    // 简单边缘着色（可扩展火焰/烟系统）
                    color.rgb = lerp(_EdgeColor.rgb * _EdgeColor.a, color.rgb, edgeFactor);
                }

                // ===== 最终 Alpha =====
                float finalAlpha = color.a * _Opacity * dissolveAlpha;

                // ===== 遮罩 =====
                #if defined(_MASK_ENABLE)
                    float2 maskUV = IN.uv;
                    #if defined(_MASKROTATEWITHMAINTEXTURE)
                        maskUV = RotateUV(maskUV, _MaintexRotation);
                    #endif
                    maskUV += _MaskSpeed.xy * time;
                    #if defined(_MASK_POLAR)
                        float2 delta = maskUV - 0.5;
                        float angle = atan2(delta.y, delta.x) * _MaskScale;
                        float2 polarUV = float2(angle / (2.0 * 3.141592), length(delta) / _MaskLength);
                        maskUV = polarUV + _MaskSpeed.xy * time;
                    #endif
                    float maskVal = SAMPLE_TEXTURE2D(_MaskTexture, sampler_MaskTexture, maskUV).r;
                    finalAlpha *= maskVal;
                #endif

                // ===== 边缘光 =====
                #if defined(_RIM_ON)
                    float3 normalWS = normalize(IN.normalWS);
                    // 如果有法线贴图则应用
                    #if defined(_NORMALMAP)
                        float3 tangentNormal = UnpackNormalScale(
                            SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, IN.uv), _NormalScale);
                        float3 binormal = cross(IN.normalWS, IN.tangentWS.xyz) * IN.tangentWS.w;
                        float3x3 TBN = float3x3(IN.tangentWS.xyz, binormal, IN.normalWS);
                        normalWS = mul(tangentNormal, TBN);
                    #endif

                    float3 viewDir = normalize(GetWorldSpaceViewDir(IN.positionWS));
                    float NdotV = dot(normalWS, viewDir);
                    float fresnel = 1.0 - saturate(NdotV + _RimOffsetXYZ);
                    fresnel = pow(fresnel, _RimPower) * _RimIntensity;
                    if (_InvertFresnel > 0.5) fresnel = 1.0 - fresnel;
                    if (_MultiSelfRim > 0.5) fresnel *= fresnel;
                    color.rgb += _RimColor.rgb * fresnel;
                #endif

                // ===== 高度雾 =====
                #if defined(_HEIGHTFOG)
                    float height = IN.positionWS.y;
                    float fogFactor = saturate((height - _HeightFogEnd) / (_HeightFogStart - _HeightFogEnd));
                    fogFactor = pow(fogFactor, _HeightFogDensity);
                    float4 fogColor = lerp(_HeightFogEndColor, _HeightFogStartColor, fogFactor);
                    color.rgb = lerp(color.rgb, fogColor.rgb, fogColor.a * fogFactor);
                #endif

                // ===== 软裁剪（防止完全透明时的绘制） =====
                clip(finalAlpha - 0.001);

                return float4(color.rgb, finalAlpha);
            }
            ENDHLSL
        }
    }

    Fallback "Hidden/InternalErrorShader"
    // CustomEditor "Effects_v2_ShaderGUI"
}