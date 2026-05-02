Shader "Boke/Addmul" {
	Properties {
		[HideInInspector] _AlphaCutoff ("Alpha Cutoff ", Range(0, 1)) = 0.5
		[HideInInspector] _EmissionColor ("Emission Color", Vector) = (1,1,1,1)
		[ASEBegin] _Color ("Color", Vector) = (1,1,1,1)
		_MainTex ("Main Tex", 2D) = "white" {}
		_qd ("qd", Float) = 1
		[ASEEnd] _opacity ("opacity", Float) = 0.5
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
        // ----------------------------------------------
        // URP 透明特效专用标签
        // ----------------------------------------------
        Tags
        {
            "RenderType" = "Transparent"           // 渲染类型：透明
            "Queue" = "Transparent"                 // 渲染队列：透明（保证在不透明物体之后绘制）
            "RenderPipeline" = "UniversalPipeline"  // 指定 URP 渲染管线
            "IgnoreProjector" = "True"              // 忽略投影器（避免透明物体受投影影响）
        }
        LOD 200

        Pass
        {
            // ----------------------------------------------
            // 1. 透明特效渲染状态设置
            // ----------------------------------------------
            Cull [__CullMode]       // 背面剔除模式（Off 时双面可见）
            ZWrite [__ZWrite]       // 深度写入（透明物体通常设为 Off，避免遮挡后面的物体）
            ZTest LEqual             // 深度测试模式（默认 LEqual）
            
            // 标准透明混合模式：SrcAlpha * 源颜色 + (1 - SrcAlpha) * 目标颜色
            Blend SrcAlpha OneMinusSrcAlpha

            // ----------------------------------------------
            // 2. 模板测试设置
            // ----------------------------------------------
            Stencil
            {
                Ref [_StencilRef]        // 模板参考值
                Comp [_StencilComp]      // 比较函数
                Pass [_StencilPassOp]    // 测试通过操作
                Fail [_StencilFailOp]    // 测试失败操作
            }

            // ----------------------------------------------
            // 3. HLSL 着色器程序开始
            // ----------------------------------------------
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            // 包含 URP 核心库（提供矩阵转换、工具函数等）
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            // ----------------------------------------------
            // 4. 纹理与采样器声明（SRP Batcher 兼容）
            // ----------------------------------------------
            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);

            // ----------------------------------------------
            // 5. CBUFFER：材质属性（SRP Batcher 兼容必须）
            // ----------------------------------------------
            CBUFFER_START(UnityPerMaterial)
                float4 _Color;
                float4 _MainTex_ST;
                float _qd;
                float _opacity;
            CBUFFER_END

            // ----------------------------------------------
            // 6. 顶点着色器输入结构
            // ----------------------------------------------
            struct Attributes
            {
                float4 positionOS : POSITION; // 模型空间顶点坐标
                float2 uv : TEXCOORD0;        // UV 坐标
            };

            // ----------------------------------------------
            // 7. 顶点着色器输出结构（片元着色器输入）
            // ----------------------------------------------
            struct Varyings
            {
                float4 positionHCS : SV_POSITION; // 裁剪空间顶点坐标
                float2 uv : TEXCOORD0;            // 传递 UV
            };

            // ----------------------------------------------
            // 8. 顶点着色器
            // ----------------------------------------------
            Varyings vert(Attributes input)
            {
                Varyings output;

                // (1) 模型空间 -> 裁剪空间（URP 标准做法，替代原手动矩阵乘法）
                output.positionHCS = TransformObjectToHClip(input.positionOS.xyz);

                // (2) 处理 UV：应用平铺与偏移（TRANSFORM_TEX 是 Unity 标准宏）
                output.uv = TRANSFORM_TEX(input.uv, _MainTex);

                return output;
            }

            // ----------------------------------------------
            // 9. 片元着色器（透明特效核心逻辑）
            // ----------------------------------------------
            half4 frag(Varyings input) : SV_Target
            {
                // (1) 采样主纹理
                half4 texColor = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv);

                // (2) 应用颜色 tint：纹理颜色 * 整体颜色
                half3 finalColor = texColor.rgb * _Color.rgb;

                // (3) 计算最终透明度：纹理 alpha * 颜色 alpha * 整体 opacity
                half finalAlpha = texColor.a * _Color.a * _opacity;

                // (4) 返回最终颜色（_qd 参数保留在结构中，可根据需要扩展使用）
                return half4(finalColor, finalAlpha);
            }
            ENDHLSL
        }
    }
    FallBack "Hidden/Universal Render Pipeline/FallbackError"
}