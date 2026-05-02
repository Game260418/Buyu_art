Shader "Boke/Addmul_niuqu_qizi" {
	Properties {
		[HideInInspector] _EmissionColor ("Emission Color", Vector) = (1,1,1,1)
		[HideInInspector] _AlphaCutoff ("Alpha Cutoff ", Range(0, 1)) = 0.5
		[ASEBegin] _Color ("Color", Vector) = (1,1,1,1)
		_MainTex ("Main Tex", 2D) = "white" {}
		_qd ("qd", Float) = 1
		_opacity ("opacity", Float) = 0.5
		_Main_Tex_speed_x ("Main_Tex_speed_x", Float) = 0
		_Main_Tex_speed_y ("Main_Tex_speed_y", Float) = 0
		_Noise ("Noise", 2D) = "white" {}
		_Noise_mask ("Noise_mask", 2D) = "white" {}
		_Noise_qd_y ("Noise_qd_y", Float) = 0
		_Noise_qd_x ("Noise_qd_x", Float) = 0
		_Noise_speed_x ("Noise_speed_x", Float) = 0
		_Noise_speed_y ("Noise_speed_y", Float) = 0
		_Mask ("Mask", 2D) = "white" {}
		_Mask_speed_x ("Mask_speed_x", Float) = 0
		[ASEEnd] _Mask_speed_y ("Mask_speed_y", Float) = 0
		[HideInInspector] _texcoord ("", 2D) = "white" {}
		[Enum(Off,0,Front,1,Back,2)] __CullMode ("CullMode(Back时背面看不见，Off时双面可见)", Float) = 0
		[Enum(Off,0,On,1)] __ZWrite ("ZWrite(开启时，会写入深度)", Float) = 0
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
        }
        LOD 200

        // 透明混合模式（可根据需要改为 Additive 或其它）
        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite [_ZWrite]
        Cull [_CullMode]

        Stencil
        {
            Ref [_StencilRef]
            Comp [_StencilComp]
            Pass [_StencilPassOp]
            Fail [_StencilFailOp]
        }

        Pass
        {
            Name "Unlit"
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.5
            #pragma multi_compile_fog

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            // --------------------------- 属性声明 ---------------------------
            float4 _Color;
            float _qd;
            float _opacity;

            float _Main_Tex_speed_x;
            float _Main_Tex_speed_y;

            float _Noise_qd_x;
            float _Noise_qd_y;
            float _Noise_speed_x;
            float _Noise_speed_y;

            float _Mask_speed_x;
            float _Mask_speed_y;

            TEXTURE2D(_MainTex);        SAMPLER(sampler_MainTex);
            TEXTURE2D(_Noise);          SAMPLER(sampler_Noise);
            TEXTURE2D(_Noise_mask);     SAMPLER(sampler_Noise_mask);
            TEXTURE2D(_Mask);           SAMPLER(sampler_Mask);

            float4 _MainTex_ST;
            float4 _Noise_ST;
            float4 _Noise_mask_ST;
            float4 _Mask_ST;

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;          // 顶点颜色
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
                float4 fogCoord : TEXCOORD1;
            };

            // 辅助函数：计算滚动 UV
            float2 ScrollUV(float2 uv, float speedX, float speedY)
            {
                return uv + float2(_Time.y * speedX, _Time.y * speedY);
            }

            Varyings vert(Attributes input)
            {
                Varyings output;

                // 标准顶点变换
                VertexPositionInputs vertexInput = GetVertexPositionInputs(input.positionOS.xyz);
                output.positionCS = vertexInput.positionCS;
                output.fogCoord = float4(vertexInput.positionCS.w, 0, 0, 0);

                // 传递基础 UV（用于最终采样）
                output.uv = TRANSFORM_TEX(input.uv, _MainTex);
                output.color = input.color;

                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                // 1. 计算滚动后的基础UV（主纹理流动）
                float2 mainUV = ScrollUV(input.uv, _Main_Tex_speed_x, _Main_Tex_speed_y);

                // 2. 噪声纹理滚动，用于采样噪声值（扭曲用）
                float2 noiseUV = ScrollUV(input.uv, _Noise_speed_x, _Noise_speed_y);
                noiseUV = TRANSFORM_TEX(noiseUV, _Noise);
                float2 noiseValue = SAMPLE_TEXTURE2D(_Noise, sampler_Noise, noiseUV).rg; // 取 RG 作为偏移方向
                // 将 [0,1] 映射到 [-1,1] 范围
                float2 offset = (noiseValue * 2.0 - 1.0) * float2(_Noise_qd_x, _Noise_qd_y);

                // 3. 噪声强度遮罩（控制扭曲强度分布）
                float2 noiseMaskUV = ScrollUV(input.uv, _Noise_speed_x, _Noise_speed_y);
                noiseMaskUV = TRANSFORM_TEX(noiseMaskUV, _Noise_mask);
                float noiseMask = SAMPLE_TEXTURE2D(_Noise_mask, sampler_Noise_mask, noiseMaskUV).r;
                offset *= noiseMask;    // 遮罩区域扭曲弱，非遮罩区域扭曲强

                // 4. 最终扭曲后的UV
                float2 finalUV = mainUV + offset;

                // 5. 采样主纹理
                half4 mainColor = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, finalUV);

                // 6. 遮罩纹理（滚动，用于颜色或alpha调制）
                float2 maskUV = ScrollUV(input.uv, _Mask_speed_x, _Mask_speed_y);
                maskUV = TRANSFORM_TEX(maskUV, _Mask);
                half4 maskColor = SAMPLE_TEXTURE2D(_Mask, sampler_Mask, maskUV);

                // 7. 最终颜色合成
                half3 finalRGB = mainColor.rgb * _Color.rgb * input.color.rgb * _qd;
                // 可选项：用遮罩影响颜色（例如 maskColor.rgb 相乘）
                finalRGB *= maskColor.rgb;

                // 8. Alpha 计算：主纹理 alpha × 材质 opacity × 顶点颜色 alpha × 遮罩 alpha（可选）
                half finalAlpha = mainColor.a * _opacity * input.color.a * maskColor.a;

                // 9. 应用雾效（只影响 RGB）
                finalRGB = MixFog(finalRGB, input.fogCoord.x);

                return half4(finalRGB, finalAlpha);
            }
            ENDHLSL
        }

        // 可选：阴影投射 Pass（特效通常不需要阴影，但为避免警告保留空 Pass）
        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.5
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            struct Attributes { float4 positionOS : POSITION; };
            struct Varyings { float4 positionCS : SV_POSITION; };
            Varyings vert(Attributes input)
            {
                Varyings output;
                output.positionCS = TransformWorldToHClip(TransformObjectToWorld(input.positionOS.xyz));
                return output;
            }
            half4 frag(Varyings input) : SV_Target { return 0; }
            ENDHLSL
        }
    }

    Fallback "Universal Render Pipeline/Unlit"
}