#!/bin/bash

# SPI Master Slave 编译脚本
# 用于在 Ubuntu 环境下编译 spi/spi_master_slave 目录下的 spi_master 和 spi_slave 项目
# 支持使用所有 CPU 核心并行编译

set -e

# 获取脚本所在目录的绝对路径
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="${SCRIPT_DIR}"
BUILD_DIR="${PROJECT_DIR}/build"

echo "=========================================="
echo "SPI Master Slave 编译脚本"
echo "=========================================="
echo "项目目录: ${PROJECT_DIR}"
echo "构建目录: ${BUILD_DIR}"
echo "=========================================="

# 检查 PICO_SDK_PATH 环境变量
if [ -z "${PICO_SDK_PATH}" ]; then
    echo "警告: PICO_SDK_PATH 环境变量未设置"
    echo "请确保已安装 Raspberry Pi Pico SDK 并设置环境变量，例如:"
    echo "  export PICO_SDK_PATH=/path/to/pico-sdk"
    echo ""
    # 尝试常见路径
    if [ -d "/opt/pico-sdk" ]; then
        echo "发现常见路径 /opt/pico-sdk，将自动使用"
        export PICO_SDK_PATH="/opt/pico-sdk"
    elif [ -d "${HOME}/Builds/pico-sdk" ]; then
        echo "发现路径 ${HOME}/pico-sdk，将自动使用"
        export PICO_SDK_PATH="${HOME}/Builds/pico-sdk"
    else
        echo "错误: 无法找到 Pico SDK，请手动设置 PICO_SDK_PATH 环境变量"
        exit 1
    fi
fi

echo "PICO_SDK_PATH: ${PICO_SDK_PATH}"

# 检查 SDK 是否存在
if [ ! -d "${PICO_SDK_PATH}" ]; then
    echo "错误: PICO_SDK_PATH '${PICO_SDK_PATH}' 不存在"
    exit 1
fi

# 获取 CPU 核心数
CPU_CORES=$(nproc)
echo "编译将使用 ${CPU_CORES} 个 CPU 核心并行处理"
echo ""

# 创建构建目录
if [ -d "${BUILD_DIR}" ]; then
    echo "清理旧的构建目录..."
    rm -rf "${BUILD_DIR}"
fi

echo "创建构建目录: ${BUILD_DIR}"
mkdir -p "${BUILD_DIR}"

# 进入构建目录
cd "${BUILD_DIR}"

# 配置 CMake
echo "=========================================="
echo "配置 CMake..."
echo "=========================================="
cmake -DCMAKE_BUILD_TYPE=Debug \
      -DPICO_PLATFORM=rp2350 \
      -DPICO_SDK_PATH="${PICO_SDK_PATH}" \
      "${PROJECT_DIR}"

# 编译 spi_master 和 spi_slave
echo ""
echo "=========================================="
echo "开始编译 spi_master 和 spi_slave..."
echo "=========================================="

# 只构建 spi_master_slave 相关的目标
make -j${CPU_CORES} spi_master spi_slave

echo ""
echo "=========================================="
echo "编译完成!"
echo "=========================================="
echo ""
echo "生成的二进制文件:"
echo "  - spi_master:    ${BUILD_DIR}/spi/spi_master_slave/spi_master/spi_master.uf2"
echo "  - spi_slave:     ${BUILD_DIR}/spi/spi_master_slave/spi_slave/spi_slave.uf2"
echo ""
echo "固件文件已准备好，可以烧录到 Raspberry Pi Pico 开发板"
echo "=========================================="
