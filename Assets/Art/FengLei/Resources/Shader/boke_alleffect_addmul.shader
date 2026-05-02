Shader "Boke/AllEffect_Addmul" {
	Properties {
		[HideInInspector] _EmissionColor ("Emission Color", Vector) = (1,1,1,1)
		[HideInInspector] _AlphaCutoff ("Alpha Cutoff ", Range(0, 1)) = 0.5
		[Enum(Add,1,Alpha,10)] [HideInInspector] _Dst ("BlendMode", Float) = 10
		[Enum(OFF,2,ON,10,M,7)] _Z ("显示层", Float) = 2
		[HDR] _Color ("Color", Vector) = (1,1,1,1)
		_MainTex ("Main Tex", 2D) = "white" {}
		_qd1 ("qd", Float) = 1
		_opacity1 ("opacity", Float) = 0
		_Main_Desaturate ("Main_Desaturate", Range(0, 1)) = 0
		_Main_Rotator ("Main_Rotator", Range(0, 360)) = 0
		_Main_Speed_U ("Main_Speed_U", Float) = 0
		_Main_Speed_V ("Main_Speed_V", Float) = 0
		[Enum(R,0,A,1)] _Main_A_R ("Main_A_R", Float) = 1
		[Enum(Repeat,0,Clmap,1)] _Main_Clamp_Switch ("Main_Clamp_Switch", Float) = 0
		[Toggle(_MAIN_CUSTOM_XY_ON)] _Main_Custom_xy ("Main_Custom_xy", Float) = 0
		[Header(________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________)] [Main(z1,_KEYWORD,on,off)] _remap ("Remap贴图", Float) = 0
		[Sub(z1)] [Ramp(_, RampMap, Assets.DataResources.Effect.BY_Textures.RampMap, 256)] _Remap_Gradient ("Remap_Gradient", 2D) = "white" {}
		[Sub(z1)] _Remap_Tex ("Remap_Tex", 2D) = "white" {}
		[Sub(z1)] _Remap_Desaturate ("Remap_Desaturate", Range(0, 1)) = 0
		[Sub(z1)] _Remap_Rotator ("Remap_Rotator", Range(0, 360)) = 0
		[Sub(z1)] _Remap_Speed_U ("Remap_Speed_U", Float) = 0
		[Sub(z1)] _Remap_Speed_V ("Remap_Speed_V", Float) = 0
		[Enum(R,0,A,1)] _Remap_A_R ("Remap_A_R", Float) = 0
		[Enum(OFF,0,ON,1)] _Remap_Follow_Main ("Remap_Follow_Main", Float) = 0
		[Enum(Repeat,0,Clmap,1)] _Remap_Clamp_Switch ("Remap_Clamp_Switch", Float) = 0
		[Header(________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________)] [Main(z2,_KEYWORD,on,off)] _mask ("遮罩贴图", Float) = 0
		[Sub(z2)] _Mask ("Mask", 2D) = "white" {}
		[Sub(z2)] _Mask_Rotator ("Mask_Rotator", Range(0, 360)) = 0
		[Sub(z2)] _Mask_Speed_U ("Mask_Speed_U", Float) = 0
		[Sub(z2)] _Mask_Speed_V ("Mask_Speed_V", Float) = 0
		[Enum(R,0,A,1)] _Mask_A_R ("Mask_A_R", Float) = 0
		[Enum(Repeat,0,Clmap,1)] _Mask_Clamp_Switch ("Mask_Clamp_Switch", Float) = 0
		[Sub(z2)] [Toggle(_MASK_CUSTOM2_XY_ON)] _Mask_Custom2_xy ("Mask_Custom2_xy", Float) = 0
		[Header(________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________)] [Enum(OFF,0,ON,1)] [Space(20)] _Noise_Switch ("Noise_Switch", Float) = 0
		[Main(z3,_KEYWORD,on,off)] _noise ("扭曲贴图", Float) = 0
		[Sub(z3)] _Noise ("Noise", 2D) = "white" {}
		[Sub(z3)] _Noise_Power_U ("Noise_Power_U", Float) = 0
		[Sub(z3)] _Noise_Power_V ("Noise_Power_V", Float) = 0
		[Sub(z3)] _Noise_Speed_U ("Noise_Speed_U", Float) = 0
		[Sub(z3)] _Noise_Speed_V ("Noise_Speed_V", Float) = 0
		[Sub(z3)] [Toggle(_NOISE_CUSTOM2_ZW_ON)] _Noise_Custom2_ZW ("Noise_Custom2_ZW", Float) = 0
		[Header(________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________)] [Enum(OFF,0,ON,1)] [Space(20)] _Dissolve_Switch ("Dissolve_Switch", Float) = 0
		[Main(z4,_KEYWORD,on,off)] _dissolve ("溶解贴图", Float) = 0
		[Sub(z4)] _Dissolve ("Dissolve", 2D) = "white" {}
		[Sub(z4)] _Dissolve_Rotator ("Dissolve_Rotator", Range(0, 360)) = 0
		[Sub(z4)] _Dissolve_Power ("Dissolve_Power", Range(0, 1)) = 0
		[Sub(z4)] _Dissolve_smooth ("Dissolve_smooth", Range(0.5, 1)) = 1
		[Sub(z4)] _Dissolve_Speed_U ("Dissolve_Speed_U", Float) = 0
		[Sub(z4)] _Dissolve_Speed_V ("Dissolve_Speed_V", Float) = 0
		[Enum(R,0,A,1)] _Dissolve_A_R ("Dissolve_A_R", Float) = 0
		[Sub(z4)] [Toggle(_DISSOLVE_CUSTOM_Z_ON)] _Dissolve_Custom_Z ("Dissolve_Custom_Z", Float) = 0
		[Sub(z4)] [Toggle(_DISSOLVE_CUSTOM2_XY_ON)] _Dissolve_Custom2_XY ("Dissolve_Custom2_XY", Float) = 0
		[Header(________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________)] [Enum(OFF,0,ON,1)] [Space(20)] _Fresnel_Switch ("Fresnel_Switch", Float) = 0
		[Enum(Fresnel,0,Bokeh,1)] _Fresnel_Bokeh ("Fresnel_Bokeh", Float) = 0
		[Toggle(_RIM_ON)] _RIM_ON ("新边缘光", Float) = 0
		[Main(z5,_KEYWORD,on,off)] _Fresnel ("菲尼尔", Float) = 0
		[Sub(z5)] [HDR] _Fresnel_Color ("Fresnel_Color", Vector) = (1,1,1,1)
		[Sub(z5)] _Fresnel_Scale ("Fresnel_Scale", Float) = 1
		[Sub(z5)] _Fresnel_Power ("Fresnel_Power", Float) = 5
		[Sub(z5)] _RimRange ("RimRange", Range(0, 2)) = 1
		[Sub(z5)] _RimHardness ("RimHardness", Range(0.0001, 30)) = 0.0001
		[Sub(z5)] _RimViewDirOffsetXYZ ("_RimViewDirOffsetXYZ", Vector) = (0,0,0,0)
		[Header(________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________)] [Enum(OFF,0,ON,1)] [Space(20)] _WPO_Switch ("WPO_Switch", Float) = 0
		[Main(z6,_KEYWORD,on,off)] _Wpo ("顶点贴图", Float) = 0
		[Sub(z6)] _WPO ("WPO", 2D) = "white" {}
		[Sub(z6)] _WPO_Power ("WPO_Power", Float) = 0
		[Sub(z6)] _WPO_Speed_U ("WPO_Speed_U", Float) = 0
		[Sub(z6)] _WPO_Speed_V ("WPO_Speed_V", Float) = 0
		[Sub(z6)] _WPO_Direction ("WPO_Direction", Vector) = (1,1,1,0)
		[Enum(Normal,0,Custom,1)] _WPO_Custom2_W ("WPO_Custom2_W", Float) = 0
		[Header(________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________________)] [Space(20)] _SoftParticle ("SoftParticle", Range(0, 10)) = 0
		[Enum(Off,0,Front,1,Back,2)] __CullMode ("CullMode(Back时背面看不见，Off时双面可见)", Float) = 0
		[Enum(Off,0,On,1)] __ZWrite ("ZWrite(开启时，会写入深度)", Float) = 0
		[Enum(UnityEngine.Rendering.CompareFunction)] __ZTest ("ZTest(深度测试)", Float) = 4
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

            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite [_ZWrite]
            ZTest [_ZTest]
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
            #pragma target 4.5

            // 特效开关（仅保留必要的 keyword）
            #pragma shader_feature_local _MAIN_CUSTOM_XY_ON
            #pragma shader_feature_local _NOISE_CUSTOM2_ZW_ON
            #pragma shader_feature_local _DISSOLVE_CUSTOM_Z_ON
            #pragma shader_feature_local _DISSOLVE_CUSTOM2_XY_ON
            #pragma shader_feature_local _RIM_ON

            // 软粒子支持
            #pragma multi_compile _ _SOFT_PARTICLES_ON

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"

            // ---------- 纹理声明 ----------
            TEXTURE2D(_MainTex);        SAMPLER(sampler_MainTex);
            TEXTURE2D(_Remap_Tex);      SAMPLER(sampler_Remap_Tex);
            TEXTURE2D(_Remap_Gradient); SAMPLER(sampler_Remap_Gradient);
            TEXTURE2D(_Mask);           SAMPLER(sampler_Mask);
            TEXTURE2D(_Noise);          SAMPLER(sampler_Noise);
            TEXTURE2D(_Dissolve);       SAMPLER(sampler_Dissolve);
            TEXTURE2D(_WPO);            SAMPLER(sampler_WPO);

            CBUFFER_START(UnityPerMaterial)
                float4 _Color;
                float4 _MainTex_ST;
                float _qd1;
                float _opacity1;
                float _Main_Desaturate;
                float _Main_Rotator;
                float _Main_Speed_U;
                float _Main_Speed_V;
                float _Main_A_R;
                float _Main_Clamp_Switch;

                float _remap;
                float4 _Remap_Tex_ST;
                float4 _Remap_Gradient_ST;
                float _Remap_Desaturate;
                float _Remap_Rotator;
                float _Remap_Speed_U;
                float _Remap_Speed_V;
                float _Remap_A_R;
                float _Remap_Follow_Main;
                float _Remap_Clamp_Switch;

                float _mask;
                float4 _Mask_ST;
                float _Mask_speed_x;
                float _Mask_speed_y;

                float _noise;
                float4 _Noise_ST;
                float _Noise_Power_U;
                float _Noise_Power_V;
                float _Noise_Speed_U;
                float _Noise_Speed_V;

                float _dissolve;
                float4 _Dissolve_ST;
                float _Dissolve_Rotator;
                float _Dissolve_Power;
                float _Dissolve_smooth;
                float _Dissolve_Speed_U;
                float _Dissolve_Speed_V;
                float _Dissolve_A_R;

                float _Fresnel;
                float _Fresnel_Bokeh;
                float4 _Fresnel_Color;
                float _Fresnel_Scale;
                float _Fresnel_Power;
                float _RimRange;
                float _RimHardness;
                float4 _RimViewDirOffsetXYZ;

                float _Wpo;
                float4 _WPO_ST;
                float _WPO_Power;
                float _WPO_Speed_U;
                float _WPO_Speed_V;
                float4 _WPO_Direction;
                float _WPO_Custom2_W;

                float _SoftParticle;
                float _AdditiveMode;
                float _SrcBlend;
                float _DstBlend;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float2 uv0 : TEXCOORD0;
                float2 uv1 : TEXCOORD1;
                float4 color : COLOR;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv_Main : TEXCOORD0;
                float2 uv_Remap : TEXCOORD1;
                float2 uv_Mask : TEXCOORD2;
                float2 uv_Noise : TEXCOORD3;
                float2 uv_Dissolve : TEXCOORD4;
                float4 color : COLOR;
                float3 positionWS : TEXCOORD5;
                float3 normalWS : TEXCOORD6;
                #ifdef _SOFT_PARTICLES_ON
                    float4 projPos : TEXCOORD7;
                #endif
            };

            // 辅助函数：UV 旋转（绕中心 0.5,0.5）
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

            // 辅助函数：UV 滚动（基于时间）
            float2 ScrollUV(float2 uv, float speedX, float speedY, float time)
            {
                uv.x += time * speedX;
                uv.y += time * speedY;
                return uv;
            }

            // 顶点着色器
            Varyings vert(Attributes input)
            {
                Varyings output = (Varyings)0;

                // 选择 UV 集
                float2 baseUV = input.uv0;
                #ifdef _MAIN_CUSTOM_XY_ON
                    baseUV = input.uv1;
                #endif

                // 顶点动画（WPO）
                float3 wpoOffset = 0;
                if (_Wpo > 0.5)
                {
                    float2 wpoUV = TRANSFORM_TEX(baseUV, _WPO);
                    wpoUV = ScrollUV(wpoUV, _WPO_Speed_U, _WPO_Speed_V, _Time.y);
                    float4 wpoTex = SAMPLE_TEXTURE2D_LOD(_WPO, sampler_WPO, wpoUV, 0);
                    float intensity = wpoTex.r;
                    wpoOffset = _WPO_Direction.xyz * intensity * _WPO_Power;
                }

                float3 positionWS = TransformObjectToWorld(input.positionOS.xyz + wpoOffset);
                output.positionCS = TransformWorldToHClip(positionWS);

                // 传递 UV（应用 Tiling/Offset）
                output.uv_Main     = TRANSFORM_TEX(baseUV, _MainTex);
                output.uv_Remap    = TRANSFORM_TEX(baseUV, _Remap_Tex);
                output.uv_Mask     = TRANSFORM_TEX(baseUV, _Mask);
                output.uv_Noise    = TRANSFORM_TEX(baseUV, _Noise);
                output.uv_Dissolve = TRANSFORM_TEX(baseUV, _Dissolve);

                output.color = input.color;
                output.positionWS = positionWS;
                output.normalWS = TransformObjectToWorldNormal(input.normalOS);

                #ifdef _SOFT_PARTICLES_ON
                    output.projPos = ComputeScreenPos(output.positionCS);
                #endif

                return output;
            }

            // 片段着色器
            half4 frag(Varyings input) : SV_Target
            {
                float time = _Time.y;

                // ---- 保护参数 ----
                float intensity = max(_qd1, 0.01);
                float opacity = max(_opacity1, 0.01);

                // ---- 1. 噪声扭曲（影响主纹理、Remap、溶解） ----
                float2 distortion = 0;
                if (_noise > 0.5)
                {
                    float2 noiseUV = ScrollUV(input.uv_Noise, _Noise_Speed_U, _Noise_Speed_V, time);
                    half4 noiseTex = SAMPLE_TEXTURE2D(_Noise, sampler_Noise, noiseUV);
                    distortion.x = (noiseTex.r - 0.5) * 2.0 * _Noise_Power_U;
                    distortion.y = (noiseTex.g - 0.5) * 2.0 * _Noise_Power_V;
                }

                // ---- 2. 主纹理采样 ----
                float2 mainUV = input.uv_Main;
                mainUV = RotateUV(mainUV, _Main_Rotator);
                mainUV = ScrollUV(mainUV, _Main_Speed_U, _Main_Speed_V, time);
                mainUV += distortion;
                if (_Main_Clamp_Switch > 0.5) mainUV = clamp(mainUV, 0, 1);
                half4 mainTex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, mainUV);
                float mainValue = (_Main_A_R > 0.5) ? mainTex.a : mainTex.r;
                half3 mainColor = mainTex.rgb;
                half grayMain = dot(mainColor, half3(0.299, 0.587, 0.114));
                mainColor = lerp(mainColor, grayMain, _Main_Desaturate);
                half3 finalColor = mainColor * _Color.rgb * intensity;
                half alpha = mainTex.a * _Color.a * opacity * input.color.a;

                // ---- 3. Remap 渐变映射 ----
                if (_remap > 0.5)
                {
                    float2 remapUV = input.uv_Remap;
                    if (_Remap_Follow_Main > 0.5)
                    {
                        remapUV = RotateUV(remapUV, _Main_Rotator);
                        remapUV = ScrollUV(remapUV, _Main_Speed_U, _Main_Speed_V, time);
                        remapUV += distortion;
                    }
                    else
                    {
                        remapUV = RotateUV(remapUV, _Remap_Rotator);
                        remapUV = ScrollUV(remapUV, _Remap_Speed_U, _Remap_Speed_V, time);
                    }
                    if (_Remap_Clamp_Switch > 0.5) remapUV = clamp(remapUV, 0, 1);
                    half4 remapTex = SAMPLE_TEXTURE2D(_Remap_Tex, sampler_Remap_Tex, remapUV);
                    float remapValue = (_Remap_A_R > 0.5) ? remapTex.a : remapTex.r;
                    float rampCoord = (_Remap_Follow_Main > 0.5) ? mainValue : remapValue;
                    float2 rampUV = float2(rampCoord, 0.5);
                    half4 rampColor = SAMPLE_TEXTURE2D(_Remap_Gradient, sampler_Remap_Gradient, rampUV);
                    finalColor *= rampColor.rgb;
                }

                // ---- 4. 遮罩（参照参考 Shader，仅滚动 + 采样 R 通道）----
                if (_mask > 0.5)
                {
                    float2 maskUV = ScrollUV(input.uv_Mask, _Mask_speed_x, _Mask_speed_y, time);
                    half maskValue = SAMPLE_TEXTURE2D(_Mask, sampler_Mask, maskUV).r;
                    alpha *= maskValue;
                }

                // ---- 5. 溶解 ----
                if (_dissolve > 0.5)
                {
                    float2 dissolveUV = input.uv_Dissolve;
                    dissolveUV = RotateUV(dissolveUV, _Dissolve_Rotator);
                    dissolveUV = ScrollUV(dissolveUV, _Dissolve_Speed_U, _Dissolve_Speed_V, time);
                    half4 dissolveTex = SAMPLE_TEXTURE2D(_Dissolve, sampler_Dissolve, dissolveUV);
                    float dissolveValue = (_Dissolve_A_R > 0.5) ? dissolveTex.a : dissolveTex.r;
                    float dissolveThreshold = _Dissolve_Power;
                    float dissolveSoft = max(0.001, (1.0 - _Dissolve_smooth) * 0.5);
                    float dissolveAlpha = saturate((dissolveValue - dissolveThreshold) / dissolveSoft);
                    clip(dissolveAlpha - 0.01);
                    alpha *= dissolveAlpha;
                }

                // ---- 6. 菲涅尔边缘光 ----
                if (_Fresnel > 0.5)
                {
                    float3 viewDirWS = SafeNormalize(_WorldSpaceCameraPos - input.positionWS);
                    float3 normalWS = normalize(input.normalWS);
                    float fresnel = 0;
                    if (_Fresnel_Bokeh > 0.5)
                    {
                        float3 rimView = viewDirWS + _RimViewDirOffsetXYZ.xyz;
                        rimView = normalize(rimView);
                        fresnel = 1.0 - saturate(dot(normalWS, rimView));
                        fresnel = pow(fresnel, _RimHardness) * _RimRange;
                    }
                    else
                    {
                        float NdotV = saturate(dot(normalWS, viewDirWS));
                        fresnel = pow(1.0 - NdotV, _Fresnel_Power) * _Fresnel_Scale;
                    }
                    finalColor += _Fresnel_Color.rgb * fresnel;
                }

                // ---- 7. 软粒子 ----
                #ifdef _SOFT_PARTICLES_ON
                    if (_SoftParticle > 0)
                    {
                        float2 screenUV = input.projPos.xy / input.projPos.w;
                        float depth = SampleSceneDepth(screenUV);
                        float sceneZ = LinearEyeDepth(depth, _ZBufferParams);
                        float partZ = input.projPos.w;
                        float diff = saturate((sceneZ - partZ) / _SoftParticle);
                        alpha *= diff;
                    }
                #endif

                // ---- 应用顶点颜色 ----
                finalColor *= input.color.rgb;
                alpha = saturate(alpha);

                return half4(finalColor, alpha);
            }
            ENDHLSL
        }
    }

    Fallback "Universal Render Pipeline/Unlit"
}