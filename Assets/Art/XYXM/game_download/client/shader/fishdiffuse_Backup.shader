Shader "Fishing3D/Fish/Opaque Diffuse" {
	Properties {
		_Color ("主色调", Vector) = (1,1,1,1)
		_SpecColor ("高光颜色", Vector) = (1,1,1,1)
		_FlowColor ("流动颜色", Vector) = (1,1,1,1)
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
		_MainTex ("主贴图(RGB)", 2D) = "White" {}
		_AlphaTex ("Alpha贴图(RA)", 2D) = "White" {}
		_AlphaA_Strength ("Alpha A Strength", Range(0, 2)) = 1
		_AlphaB_Strength ("Alpha B Strength", Range(0, 2)) = 1
		_Cube ("反射Cubemap", Cube) = "Black" {}
		_NoiseTex ("噪声贴图", 2D) = "White" {}
		_Albedo ("环境光强度", Range(0, 1)) = 0.5
		_Shininess ("亮度", Range(0.01, 3)) = 1.5
		_Gloss ("光泽度", Range(0, 1)) = 0.5
		_Reflection ("反射值", Range(0, 1)) = 0.5
		_FrezFalloff ("边缘Alpha衰减", Range(0, 10)) = 4
		_FlowStrenth ("流动强度", Float) = 1
		_FlowTime ("流动增量时间", Float) = 0
		_Scale ("阴影缩放", Float) = 1
	}
	//DummyShaderTextExporter
	SubShader{
		Tags { "RenderType"="Opaque" }
		LOD 200

		Pass
		{
			Tags { "LightMode"="ForwardBase" }
		
			CGPROGRAM
			
			#pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fwdbase
            #pragma multi_compile_fog
            #pragma target 3.0

			#include "UnityCG.cginc"
            #include "Lighting.cginc"
            #include "AutoLight.cginc"
			
			fixed4 _Color;
            fixed4 _Specular;
            fixed4 _FlowColor;
            fixed _HitColorValue;
            fixed _HitSaturation;
            fixed4 _HitColor;
            fixed4 _PreHitColor;
            fixed _TestGrayFlag;
            fixed4 _TestGrayColor;
            fixed _HitAniValue;
            fixed _FrozenColorValue;
            fixed _FrozenSaturation;
            fixed4 _FrozenColor;
            fixed _Alpha;
            sampler2D _MainTex;
            float4 _MainTex_ST;
            sampler2D _AlphaTex;
            float4 _AlphaTex_ST;
            fixed _AlphaA_Strength;
            fixed _AlphaB_Strength;
            samplerCUBE _Cube;
            sampler2D _NoiseTex;
            float4 _NoiseTex_ST;
            fixed _Albedo;
            half _Shininess;
            fixed _Gloss;
            fixed _Reflection;
            fixed _FrezFalloff;
            fixed _FlowStrenth;
            fixed _FlowTime;
            float _Scale;

			struct a2v {
				float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD0;
                float4 texcoord1 : TEXCOORD1;
                float4 tangent : TANGENT;
			};
			
			struct v2f {
				float4 pos : SV_POSITION;
                float2 uv : TEXCOORD0;
                float2 uv2 : TEXCOORD1;
                float3 worldPos : TEXCOORD2;
                float3 worldNormal : TEXCOORD3;
                float3 worldViewDir : TEXCOORD4;
                float3 worldRefl : TEXCOORD5;
                SHADOW_COORDS(6)
                UNITY_FOG_COORDS(7)
			};

			v2f vert(a2v v) {
				v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.texcoord, _MainTex);
                o.uv2 = TRANSFORM_TEX(v.texcoord1, _AlphaTex);
                
                float3 worldPos = mul(unity_ObjectToWorld, v.vertex).xyz;
                o.worldPos = worldPos;
                o.worldNormal = UnityObjectToWorldNormal(v.normal);
                o.worldViewDir = UnityWorldSpaceViewDir(worldPos);
                
                // 计算反射向量
                float3 worldViewDir = normalize(o.worldViewDir);
                float3 worldNormal = normalize(o.worldNormal);
                o.worldRefl = reflect(-worldViewDir, worldNormal);
                
                TRANSFER_SHADOW(o);
                UNITY_TRANSFER_FOG(o, o.pos);
                
                return o;
			}

			fixed4 frag(v2f i) : SV_Target {
				// 采样主贴图
                fixed4 mainTex = tex2D(_MainTex, i.uv);
                fixed4 albedo = mainTex * _Color;

				// 采样噪声贴图用于流动效果
                float2 flowUV = i.uv + float2(_FlowTime * _FlowStrenth, 0);
                fixed noise = tex2D(_NoiseTex, flowUV).r;

				// 法线和光照计算
                float3 worldNormal = normalize(i.worldNormal);
                float3 worldViewDir = normalize(i.worldViewDir);

				// 漫反射光照
                float3 lightDir = normalize(_WorldSpaceLightPos0.xyz);
                float3 lightColor = _LightColor0.rgb;

                float diff = max(0, dot(worldNormal, lightDir));
                float3 diffuse = diff * lightColor * albedo.rgb * _Albedo;
                
                // 高光计算 (Blinn-Phong)
                float3 halfDir = normalize(lightDir + worldViewDir);
                float spec = pow(max(0, dot(worldNormal, halfDir)), _Shininess * 128) * _Gloss;
                float3 specular = spec * _SpecColor.rgb * lightColor;
                
                // 反射计算
                fixed3 reflection = texCUBE(_Cube, i.worldRefl).rgb * _Reflection;
                
                // Alpha处理 (从Alpha贴图采样)
                fixed4 alphaTex = tex2D(_AlphaTex, i.uv2);
                fixed alpha = (alphaTex.r * _AlphaA_Strength + alphaTex.a * _AlphaB_Strength) * _Alpha;
                
                // 基础颜色组合
                fixed3 finalColor = diffuse + specular + reflection;
                
                // 流动颜色影响  ------暂时用不上，先注释掉
                finalColor += _FlowColor.rgb * noise * _FlowStrenth*0.15;
                
                // 击中效果处理
                fixed hitLerp = saturate(_HitColorValue + _HitAniValue);
                fixed3 hitColor = lerp(0, _HitColor.rgb, hitLerp);
                
                // 饱和度调整
                fixed gray = dot(hitColor, fixed3(0.3, 0.59, 0.11));
                hitColor = lerp(hitColor, fixed3(gray, gray, gray), _HitSaturation);
                finalColor+=hitColor;
                
                // 冰冻效果处理
                fixed3 frozenLerp = lerp(0, _FrozenColor.rgb, _FrozenColorValue);
                gray = dot(frozenLerp, fixed3(0.3, 0.59, 0.11));
                frozenLerp = lerp(frozenLerp, fixed3(gray, gray, gray), _FrozenSaturation);
                finalColor+=frozenLerp;
                
                // 灰度标志测试  ------暂时用不上，先注释掉
                finalColor += lerp(frozenLerp, _TestGrayColor.rgb, 1-_TestGrayFlag);
                
                // 阴影处理
                fixed shadow = SHADOW_ATTENUATION(i);
                finalColor = finalColor*shadow*_Scale;
                
                // 环境光和边缘衰减
                float fresnel = pow(1.0 - abs(dot(worldNormal, worldViewDir)), 10-_FrezFalloff);
                finalColor += albedo.rgb * UNITY_LIGHTMODEL_AMBIENT.rgb * fresnel;
                
                // 雾效
                UNITY_APPLY_FOG(i.fogCoord, finalColor);

                return fixed4(finalColor, alpha);
			}
			
			ENDCG
			
		}

		// 阴影投射Pass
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
	Fallback "Diffuse"
}