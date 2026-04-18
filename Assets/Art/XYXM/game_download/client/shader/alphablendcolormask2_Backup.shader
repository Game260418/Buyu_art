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
	SubShader {
        // 透明粒子渲染设置
        Tags { "RenderType"="Transparent" "Queue"="Transparent" "IgnoreProjector"="True" }
        LOD 200
        
        // 透明混合模式
        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite Off
        Cull Off
        
        // 前向渲染Pass
        Pass {
            Name "FORWARD"
            Tags { "LightMode" = "ForwardBase" }
            
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fog
            #pragma target 3.0
            
            #include "UnityCG.cginc"
            
            // 属性变量
            fixed4 _TintColor;
            fixed4 _Color;
            sampler2D _MainTex;
            float4 _MainTex_ST;
            sampler2D _ColorMaskTex;
            float4 _ColorMaskTex_ST;
            float _Level;
            
            // 顶点输入结构
            struct appdata {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
            };
            
            // 顶点输出结构
            struct v2f {
                float4 pos : SV_POSITION;
                float2 uv : TEXCOORD0;
                float2 uvMask : TEXCOORD1;
                fixed4 color : COLOR;
                UNITY_FOG_COORDS(2)
            };
            
            // 顶点着色器
            v2f vert(appdata v) {
                v2f o;
                // 顶点变换
                o.pos = UnityObjectToClipPos(v.vertex);
                // UV变换
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                o.uvMask = TRANSFORM_TEX(v.uv, _ColorMaskTex);
                // 顶点颜色传递
                o.color = v.color;
                // 雾效坐标
                UNITY_TRANSFER_FOG(o, o.pos);
                return o;
            }
            
            // 片段着色器
            fixed4 frag(v2f i) : SV_Target {
                // 采样主纹理
                fixed4 mainTex = tex2D(_MainTex, i.uv);
                // 采样颜色遮罩纹理
                fixed4 maskTex = tex2D(_ColorMaskTex, i.uvMask);
                
                // 颜色计算
                // 最终颜色 = 主纹理 * 颜色遮罩 * 主色调 * 顶点颜色 * 亮度
                fixed4 finalColor = mainTex * maskTex * _TintColor * _Color * i.color;
                finalColor.rgb *= _Level;
                
                // Alpha值取自主纹理的Alpha通道
                finalColor.a = mainTex.a * _TintColor.a * _Color.a * i.color.a;
                
                // 应用雾效
                UNITY_APPLY_FOG(i.fogCoord, finalColor);
                
                return finalColor;
            }
            
            ENDCG
        }
        
        // 阴影投射Pass（粒子通常不需要阴影，但保留以防万一）
        Pass {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }
            
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_shadowcaster
            #include "UnityCG.cginc"
            
            struct v2f {
                V2F_SHADOW_CASTER;
            };
            
            v2f vert(appdata_base v) {
                v2f o;
                TRANSFER_SHADOW_CASTER_NORMALOFFSET(o)
                return o;
            }
            
            float4 frag(v2f i) : SV_Target {
                SHADOW_CASTER_FRAGMENT(i)
            }
            ENDCG
        }
    }
    
    Fallback "Transparent/VertexLit"
}