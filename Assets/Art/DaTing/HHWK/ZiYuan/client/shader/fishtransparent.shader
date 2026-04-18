Shader "Fishing3D/FishTransparent" {
	Properties {
		_Color ("主色调", Vector) = (1,1,1,1)
		_SpecColor ("高光颜色", Vector) = (1,1,1,1)
		_GrayValue ("GrayValue", Range(0, 1)) = 0
		_HitColorValue ("击中颜色显示", Range(0, 1)) = 0
		_HitSaturation ("击中颜色饱和", Range(-10, 10)) = 0.2
		_HitColor ("击中最终颜色", Vector) = (1,0,0,1)
		_PreHitColor ("pre hit color", Vector) = (1,0,0,1)
		_TestGrayFlag ("gray flag", Range(0, 1)) = 1
		_TestGrayColor ("gray color", Vector) = (0.1,0.1,0.1,0.1)
		_HitAniValue ("击中动画渐变", Range(0, 1)) = 0
		_FrozenColorValue ("冰冻颜色显示", Range(0, 1)) = 0
		_FrozenSaturation ("冰冻颜色饱和", Range(-10, 10)) = 0.2
		_FrozenColor ("冰冻颜色", Vector) = (0.564,1,1,1)
		_Alpha ("透明度", Float) = 1
		_MainTex ("主贴图(RGB)", 2D) = "white" {}
		_AlphaTex ("Alpha贴图(R)", 2D) = "white" {}
		_AlphaA_Strength ("Alpha A Strength", Range(0, 2)) = 1
		_AlphaB_Strength ("Alpha B Strength", Range(0, 2)) = 1
		_Cube ("反射Cubemap", Cube) = "Black" {}
		_Albedo ("环境光强度", Range(0, 1)) = 0.5
		_Shininess ("亮度", Range(0.01, 3)) = 1.5
		_Gloss ("光泽度", Range(0, 1)) = 0.5
		_Reflection ("反射值", Range(0, 1)) = 0.5
		_FrezFalloff ("高光边缘衰减", Range(0, 10)) = 4
		_Scale ("阴影缩放", Float) = 1
	}
	//DummyShaderTextExporter
	SubShader
    {
        Tags 
        { 
            "RenderType" = "Transparent" 
            "RenderPipeline" = "UniversalPipeline"
            "Queue" = "Transparent"
        }
        LOD 200
        
        // 透明混合模式
        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite Off

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }
            
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile_fog
            
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            
            CBUFFER_START(UnityPerMaterial)
                float4 _Color;
                float4 _SpecColor;
                float _GrayValue;
                float _HitColorValue;
                float _HitSaturation;
                float4 _HitColor;
                float4 _PreHitColor;
                float _TestGrayFlag;
                float4 _TestGrayColor;
                float _HitAniValue;
                float _FrozenColorValue;
                float _FrozenSaturation;
                float4 _FrozenColor;
                float _Alpha;
                float4 _MainTex_ST;
                float4 _AlphaTex_ST;
                float _AlphaA_Strength;
                float _AlphaB_Strength;
                float _Albedo;
                half _Shininess;
                float _Gloss;
                float _Reflection;
                float _FrezFalloff;
                float _Scale;
            CBUFFER_END
            
            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            TEXTURE2D(_AlphaTex);
            SAMPLER(sampler_AlphaTex);
            TEXTURECUBE(_Cube);
            SAMPLER(sampler_Cube);
            
            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float4 texcoord : TEXCOORD0;
                float4 texcoord1 : TEXCOORD1;
            };
            
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float2 uv2 : TEXCOORD1;
                float3 positionWS : TEXCOORD2;
                float3 normalWS : TEXCOORD3;
                float3 viewDirWS : TEXCOORD4;
                float3 reflectWS : TEXCOORD5;
                float fogCoord : TEXCOORD6;
                float4 shadowCoord : TEXCOORD7;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;
                
                VertexPositionInputs vertexInput = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normalInput = GetVertexNormalInputs(input.normalOS);
                
                output.positionCS = vertexInput.positionCS;
                output.uv = TRANSFORM_TEX(input.texcoord, _MainTex);
                output.uv2 = TRANSFORM_TEX(input.texcoord1, _AlphaTex);
                output.positionWS = vertexInput.positionWS;
                output.normalWS = normalInput.normalWS;
                output.viewDirWS = GetWorldSpaceViewDir(vertexInput.positionWS);
                
                // 计算反射向量
                float3 viewDirWS = normalize(output.viewDirWS);
                float3 normalWS = normalize(output.normalWS);
                output.reflectWS = reflect(-viewDirWS, normalWS);
                
                output.fogCoord = ComputeFogFactor(vertexInput.positionCS.z);
                output.shadowCoord = GetShadowCoord(vertexInput);
                
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                // 采样主贴图
                half4 mainTex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv);
                half4 albedo = mainTex * _Color;
                
                // 计算透明度（使用Alpha贴图的R通道）
                half4 alphaTex = SAMPLE_TEXTURE2D(_AlphaTex, sampler_AlphaTex, input.uv2);
                half alpha = alphaTex.r * _AlphaA_Strength * _Alpha;
                
                // 获取光照信息
                InputData lightingInput = (InputData)0;
                lightingInput.positionWS = input.positionWS;
                lightingInput.normalWS = normalize(input.normalWS);
                lightingInput.viewDirectionWS = normalize(input.viewDirWS);
                lightingInput.shadowCoord = input.shadowCoord;
                lightingInput.fogCoord = input.fogCoord;
                
                // 获取主光源
                Light mainLight = GetMainLight(lightingInput.shadowCoord);
                float3 lightDir = mainLight.direction;
                float3 lightColor = mainLight.color;
                float shadowAttenuation = mainLight.shadowAttenuation;
                
                // 漫反射
                float diff = saturate(dot(lightingInput.normalWS, lightDir));
                float3 diffuse = diff * lightColor * albedo.rgb * _Albedo;
                
                // 高光
                float3 halfDir = normalize(lightDir + lightingInput.viewDirectionWS);
                float spec = pow(saturate(dot(lightingInput.normalWS, halfDir)), _Shininess * 128) * _Gloss;
                float3 specular = spec * _SpecColor.rgb * lightColor;
                
                // 反射
                half3 reflection = SAMPLE_TEXTURECUBE(_Cube, sampler_Cube, input.reflectWS).rgb * _Reflection;
                
                // 颜色组合
                half3 finalColor = diffuse + specular + reflection;
                
                // 灰度效果
                if (_GrayValue > 0)
                {
                    half gray = dot(finalColor, half3(0.3, 0.59, 0.11));
                    finalColor = lerp(finalColor, half3(gray, gray, gray), _GrayValue);
                }
                
                // 击中效果
                half hitLerp = saturate(_HitColorValue + _HitAniValue);
                half3 hitColor = lerp(0, _HitColor.rgb, hitLerp);
                half grayHit = dot(hitColor, half3(0.3, 0.59, 0.11));
                hitColor = lerp(hitColor, half3(grayHit, grayHit, grayHit), _HitSaturation);
                finalColor += hitColor;
                
                // 冰冻效果
                half3 frozenLerp = lerp(0, _FrozenColor.rgb, _FrozenColorValue);
                half grayFrozen = dot(frozenLerp, half3(0.3, 0.59, 0.11));
                frozenLerp = lerp(frozenLerp, half3(grayFrozen, grayFrozen, grayFrozen), _FrozenSaturation);
                finalColor += frozenLerp;
                
                // 灰度测试标志
                finalColor += lerp(frozenLerp, _TestGrayColor.rgb, 1 - _TestGrayFlag);
                
                // 应用阴影
                finalColor *= shadowAttenuation * _Scale;
                
                // 菲涅尔边缘光
                float fresnel = pow(1.0 - abs(dot(lightingInput.normalWS, lightingInput.viewDirectionWS)), 10 - _FrezFalloff);
                finalColor += albedo.rgb * half3(unity_SHAr.w, unity_SHAg.w, unity_SHAb.w) * fresnel;
                
                // 应用雾效
                finalColor = MixFog(finalColor, input.fogCoord);
                
                return half4(finalColor, alpha);
            }
            
            ENDHLSL
        }

        // 阴影投射Pass
        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }
            
            HLSLPROGRAM
            #pragma vertex ShadowPassVertex
            #pragma fragment ShadowPassFragment
            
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
            
            Varyings ShadowPassVertex(Attributes input)
            {
                Varyings output;
                float3 positionWS = TransformObjectToWorld(input.positionOS.xyz);
                output.positionCS = TransformWorldToHClip(ApplyShadowBias(positionWS, input.normalOS, float3(0,0,0)));
                return output;
            }
            
            half4 ShadowPassFragment(Varyings input) : SV_TARGET
            {
                return 0;
            }
            ENDHLSL
        }
        
        // 深度写入Pass（透明物体通常需要）
        Pass
        {
            Name "DepthOnly"
            Tags { "LightMode" = "DepthOnly" }
            
            HLSLPROGRAM
            #pragma vertex DepthOnlyVertex
            #pragma fragment DepthOnlyFragment
            
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            
            struct Attributes
            {
                float4 positionOS : POSITION;
            };
            
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
            };
            
            Varyings DepthOnlyVertex(Attributes input)
            {
                Varyings output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                return output;
            }
            
            half4 DepthOnlyFragment(Varyings input) : SV_TARGET
            {
                return 0;
            }
            ENDHLSL
        }
    }
    FallBack "Universal Render Pipeline/Simple Lit"
}