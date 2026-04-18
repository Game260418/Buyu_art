Shader "S_Game_Particle/AlpahBlendColorMask2" {
	Properties {
		_TintColor ("Tint Color", Vector) = (0.5,0.5,0.5,0.5)
		_Color ("INVALID_UTF8_STRING", Vector) = (1,1,1,1)
		_MainTex ("Particle Texture", 2D) = "white" {}
		[WrapMode] _MainTex_Wrap ("Particle Tex Wrap Mode", Float) = 0
		_ColorMaskTex ("Color Mask Texture", 2D) = "white" {}
		[WrapMode] _ColorMaskTex ("Color Mask Tex Wrap Mode", Float) = 0
		_Level ("Brightness", Float) = 1
	}
	//DummyShaderTextExporter
	SubShader
    {
        Tags 
        { 
            "RenderType" = "Transparent" 
            "RenderPipeline" = "UniversalPipeline"
            "Queue" = "Transparent"
            "IgnoreProjector" = "True"
        }
        LOD 200
        
        // 透明混合模式
        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite Off
        Cull Off

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }
            
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fog
            
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            
            CBUFFER_START(UnityPerMaterial)
                float4 _TintColor;
                float4 _Color;
                float4 _MainTex_ST;
                float4 _ColorMaskTex_ST;
                float _Level;
            CBUFFER_END
            
            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            TEXTURE2D(_ColorMaskTex);
            SAMPLER(sampler_ColorMaskTex);
            
            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
            };
            
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float2 uvMask : TEXCOORD1;
                float4 color : COLOR;
                float fogCoord : TEXCOORD2;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;
                
                VertexPositionInputs vertexInput = GetVertexPositionInputs(input.positionOS.xyz);
                output.positionCS = vertexInput.positionCS;
                
                // UV变换
                output.uv = TRANSFORM_TEX(input.uv, _MainTex);
                output.uvMask = TRANSFORM_TEX(input.uv, _ColorMaskTex);
                
                // 顶点颜色传递
                output.color = input.color;
                
                // 雾效坐标
                output.fogCoord = ComputeFogFactor(vertexInput.positionCS.z);
                
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                // 采样主纹理
                half4 mainTex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv);
                // 采样颜色遮罩纹理
                half4 maskTex = SAMPLE_TEXTURE2D(_ColorMaskTex, sampler_ColorMaskTex, input.uvMask);
                
                // 颜色计算
                // 最终颜色 = 主纹理 * 颜色遮罩 * 主色调 * 颜色 * 顶点颜色 * 亮度
                half4 finalColor = mainTex * maskTex * _TintColor * _Color * input.color;
                finalColor.rgb *= _Level;
                
                // Alpha值取自主纹理的Alpha通道，并乘以相关颜色和顶点Alpha
                finalColor.a = mainTex.a * _TintColor.a * _Color.a * input.color.a;
                
                // 应用雾效
                finalColor.rgb = MixFog(finalColor.rgb, input.fogCoord);
                
                return finalColor;
            }
            
            ENDHLSL
        }
        
        // 阴影投射Pass（粒子通常不需要阴影，但保留以防万一）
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
        
        // 深度写入Pass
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
    FallBack "Universal Render Pipeline/Unlit"
}