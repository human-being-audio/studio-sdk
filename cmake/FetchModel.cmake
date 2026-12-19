# Generic SHA-256 verified neural model fetcher for HBA standalone plugins (zero binary weights in Git).
#
# Usage:
#   include("${HBA_STUDIO_ROOT}/cmake/FetchModel.cmake")
#   hba_fetch_model(
#       OUT_VAR        BB_STAGED_MODEL
#       STAGE_FILENAME Breakbone.bbm
#       CACHE_FILENAME Breakbone-v2.bbm
#       CACHE_SUBDIR   breakbone
#       URL            https://huggingface.co/seandearnaley/breakbone/resolve/main/Breakbone-v2.bbm
#       SHA256         4249ac40fa1fafdf1308fa2935777c8152a81cb3e06aaa6c64cf8461d16ca5ae
#       ENV_VAR        BREAKBONE_MODEL
#       OVERRIDE_VAR   BB_MODEL_FILE
#   )
function(hba_fetch_model)
    set(oneValueArgs OUT_VAR STAGE_FILENAME CACHE_FILENAME CACHE_SUBDIR URL SHA256 ENV_VAR OVERRIDE_VAR)
    cmake_parse_arguments(ARG "" "${oneValueArgs}" "" ${ARGN})

    foreach(req OUT_VAR STAGE_FILENAME CACHE_FILENAME CACHE_SUBDIR URL SHA256)
        if(NOT ARG_${req})
            message(FATAL_ERROR "hba_fetch_model: missing required argument ${req}")
        endif()
    endforeach()

    if(ARG_OVERRIDE_VAR)
        set(${ARG_OVERRIDE_VAR} "" CACHE FILEPATH "Optional local path to ${ARG_CACHE_FILENAME}")
    endif()

    set(_src "")
    if(ARG_OVERRIDE_VAR AND ${ARG_OVERRIDE_VAR} AND EXISTS "${${ARG_OVERRIDE_VAR}}")
        set(_src "${${ARG_OVERRIDE_VAR}}")
    elseif(ARG_ENV_VAR AND DEFINED ENV{${ARG_ENV_VAR}} AND EXISTS "$ENV{${ARG_ENV_VAR}}")
        set(_src "$ENV{${ARG_ENV_VAR}}")
    elseif(EXISTS "${PROJECT_SOURCE_DIR}/models/${ARG_STAGE_FILENAME}")
        set(_src "${PROJECT_SOURCE_DIR}/models/${ARG_STAGE_FILENAME}")
    else()
        if(DEFINED ENV{XDG_CACHE_HOME} AND NOT "$ENV{XDG_CACHE_HOME}" STREQUAL "")
            set(_cache_dir "$ENV{XDG_CACHE_HOME}/${ARG_CACHE_SUBDIR}")
        elseif(WIN32 AND DEFINED ENV{LOCALAPPDATA} AND NOT "$ENV{LOCALAPPDATA}" STREQUAL "")
            set(_cache_dir "$ENV{LOCALAPPDATA}/${ARG_CACHE_SUBDIR}")
        elseif(DEFINED ENV{HOME} AND NOT "$ENV{HOME}" STREQUAL "")
            set(_cache_dir "$ENV{HOME}/.cache/${ARG_CACHE_SUBDIR}")
        else()
            set(_cache_dir "${CMAKE_BINARY_DIR}/_weights_cache/${ARG_CACHE_SUBDIR}")
        endif()
        set(_src "${_cache_dir}/${ARG_CACHE_FILENAME}")
        if(NOT EXISTS "${_src}")
            file(MAKE_DIRECTORY "${_cache_dir}")
            message(STATUS "${PROJECT_NAME}: downloading ${ARG_CACHE_FILENAME} from ${ARG_URL}")
            set(_headers "")
            if(DEFINED ENV{HF_TOKEN} AND NOT "$ENV{HF_TOKEN}" STREQUAL "")
                list(APPEND _headers HTTPHEADER "Authorization: Bearer $ENV{HF_TOKEN}")
            endif()
            file(DOWNLOAD "${ARG_URL}" "${_src}"
                EXPECTED_HASH "SHA256=${ARG_SHA256}"
                STATUS _dl_status
                SHOW_PROGRESS
                ${_headers})
            list(GET _dl_status 0 _dl_code)
            if(NOT _dl_code EQUAL 0)
                file(REMOVE "${_src}")
                list(GET _dl_status 1 _dl_msg)
                message(FATAL_ERROR "${PROJECT_NAME}: failed to download ${ARG_CACHE_FILENAME} (${_dl_msg}). "
                                    "Set ${ARG_ENV_VAR} or pass -D${ARG_OVERRIDE_VAR}=/path/to/${ARG_CACHE_FILENAME}.")
            endif()
        endif()
    endif()

    file(SHA256 "${_src}" _actual_sha256)
    if(NOT _actual_sha256 STREQUAL "${ARG_SHA256}")
        message(FATAL_ERROR "${PROJECT_NAME}: SHA-256 mismatch for ${_src}:\n"
                            "  got:      ${_actual_sha256}\n"
                            "  expected: ${ARG_SHA256}")
    endif()

    set(_staged "${CMAKE_BINARY_DIR}/models/${ARG_STAGE_FILENAME}")
    file(MAKE_DIRECTORY "${CMAKE_BINARY_DIR}/models")
    file(COPY_FILE "${_src}" "${_staged}" ONLY_IF_DIFFERENT)
    message(STATUS "${PROJECT_NAME}: using verified weights ${_src}")
    set(${ARG_OUT_VAR} "${_staged}" PARENT_SCOPE)
endfunction()
