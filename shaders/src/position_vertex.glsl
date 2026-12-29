gl_Position = gl_ModelViewProjectionMatrix * gl_Vertex;

#ifdef FOLIAGE_V  // Lógica optimizada para follaje y bloques generales
    
    isFoliage = 0.0;
    isTranslucent = 0.0;

    // Comprobamos si la entidad actual es un tipo de follaje.
    bool isFoliageEntity = (
        mc_Entity.x == ENTITY_LOWERGRASS ||
        mc_Entity.x == ENTITY_UPPERGRASS ||
        mc_Entity.x == ENTITY_SMALLGRASS ||
        mc_Entity.x == ENTITY_SMALLENTS ||
        mc_Entity.x == ENTITY_LEAVES ||
        mc_Entity.x == ENTITY_SMALLENTS_NW
    );

    if (mc_Entity.x == ENTITY_TRANSLUCENT) {
        isTranslucent = 0.4;
    }

    vec4 viewPosition = gl_ModelViewMatrix * gl_Vertex;
    vec4 position = gbufferModelViewInverse * viewPosition;
    
    if (isFoliageEntity) {
        isFoliage = 0.4;

        #if WAVING == 1
            if (mc_Entity.x != ENTITY_SMALLENTS_NW) {
                vec3 worldpos = position.xyz + cameraPosition;

                // Lógica original para calcular el peso del movimiento
                float weight = float(gl_MultiTexCoord0.t < mc_midTexCoord.t);

                if (mc_Entity.x == ENTITY_UPPERGRASS) {
                    weight += 1.0;
                } else if (mc_Entity.x == ENTITY_LEAVES) {
                    weight = .3;
                } else if (mc_Entity.x == ENTITY_SMALLENTS && (weight > 0.9 || fract(worldpos.y + 0.0675) > 0.01)) {
                    weight = 1.0;
                }

                weight *= lmcoord.y * lmcoord.y;
                
                // Calculamos el DESPLAZAMIENTO y lo añadimos a la posición base ya calculada.
                vec3 waveOffsetWorld = wave_move(worldpos.xzy) * weight * (0.03 + (rainStrength * .05));
                vec4 waveOffsetClip = gl_ModelViewProjectionMatrix * vec4(waveOffsetWorld, 0.0);
                
                gl_Position += waveOffsetClip;
            }
        #endif
    }

#else // Lógica para cuando no es un shader con follaje (p. ej. entidades)

    vec4 viewPosition = gl_ModelViewMatrix * gl_Vertex;
    #ifndef NO_SHADOWS
        #ifdef SHADOW_CASTING
            vec4 position = gbufferModelViewInverse * viewPosition;
        #endif
    #endif
    
#endif

#ifdef EMMISIVE_V
    float isFakeEmmisor = float(mc_Entity.x == ENTITY_F_EMMISIVE);
#endif

#if AA_TYPE > 1
    #if (!defined GBUFFER_ENTITIES && !defined GBUFFER_ENTITIES_GLOW && !defined GBUFFER_BLOCK && !defined GBUFFER_BLOCK_TRANSLUCENT && !defined GBUFFER_TEXTURED && !defined GBUFFER_HAND && !defined GBUFFER_HAND_WATER && !defined GBUFFER_ARMOR_GLINT && !defined GBUFFER_SPIDEREYES && !defined GBUFFER_WEATHER && !defined GBUFFER_PARTICLES && !defined GBUFFER_PARTICLES_TRANSLUCENT && defined SELECTIVE_TAA_V2) || !defined SELECTIVE_TAA_V2
        gl_Position.xy += taaOffset * gl_Position.w;
    #endif
    // #elif is not correctly supported on optifine. Used a new #if block instead
    #if (defined GBUFFER_ENTITIES || defined GBUFFER_ENTITIES_GLOW || defined GBUFFER_BLOCK || defined GBUFFER_BLOCK_TRANSLUCENT || defined GBUFFER_TEXTURED || defined GBUFFER_HAND || defined GBUFFER_HAND_WATER || defined GBUFFER_ARMOR_GLINT || defined GBUFFER_SPIDEREYES || defined GBUFFER_WEATHER || defined GBUFFER_PARTICLES || defined GBUFFER_PARTICLES_TRANSLUCENT) && defined SELECTIVE_TAA_V2
        gl_Position.xy += fixedTaaCorrection * gl_Position.w;
    #endif
#endif

#ifndef SHADER_BASIC
    vec4 homopos = gbufferProjectionInverse * vec4(gl_Position.xyz / gl_Position.w, 1.0);
    vec3 viewPos = homopos.xyz / homopos.w;

    #if defined GBUFFER_CLOUDS
        gl_FogFragCoord = length(viewPos.xz);
    #else
        gl_FogFragCoord = length(viewPos.xyz);
    #endif
#endif

#if defined SHADOW_CASTING && SHADOW_LOCK > 0 && !defined NETHER && !defined GBUFFER_BASIC && !defined GBUFFER_CLOUDS && !defined GBUFFER_ARMOR_GLINT && !defined GBUFFER_SPIDEREYES
    vWorldPos = position.xyz;
#endif
