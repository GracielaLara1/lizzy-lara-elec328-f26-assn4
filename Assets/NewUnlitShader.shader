
Shader "Custom/PerspectiveProjection"
{
    Properties
    {
        _UserViewTexture ("User View Texture", 2D) = "black" {}
    }

    SubShader
    {
        Tags
        {
            "RenderType" = "Opaque"
            "RenderPipeline" = "UniversalPipeline"
            "Queue" = "Geometry"
        }

        Pass
        {
            Cull Back
            ZWrite On
            ZTest LEqual

            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            TEXTURE2D(_UserViewTexture);
            SAMPLER(sampler_UserViewTexture);

            float4x4 _UserViewProjection;

            struct Attributes
            {
                float4 positionOS : POSITION;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 positionWS : TEXCOORD0;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

                output.positionWS =
                    TransformObjectToWorld(input.positionOS.xyz);

                output.positionCS =
                    TransformWorldToHClip(output.positionWS);

                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);

                // World space to User Camera clip space
                float4 clipPos = mul(
                    _UserViewProjection,
                    float4(input.positionWS, 1.0)
                );

                // Reject points behind the camera
                if (clipPos.w <= 0.00001)
                    return half4(0, 0, 0, 1);

                // Perspective divide
                float3 ndc = clipPos.xyz / clipPos.w;

                // Reject points outside the camera frustum
                if (any(abs(ndc) > 1.0))
                    return half4(0, 0, 0, 1);

                // Convert NDC to texture UV coordinates
                float2 uv = ndc.xy * 0.5 + 0.5;

                // Sample the projected image
                return SAMPLE_TEXTURE2D(
                    _UserViewTexture,
                    sampler_UserViewTexture,
                    uv
                );
            }

            ENDHLSL
        }
    }
}
