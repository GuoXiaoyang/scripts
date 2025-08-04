#!/bin/bash

# ==============================================================================
# AWS S3 文件上传脚本
#
# 功能: 上传指定文件到 S3，并返回其 CloudFront 公开访问 URL。
# 用法: ./upload_s3.sh <本地文件路径> <远端S3路径>
# 示例: ./upload_s3.sh ./website-og-logo.png Public/Assets/logo/website-og-logo.png
# ==============================================================================

# --- 配置区 ---
# 请根据您的环境修改这些变量
S3_BUCKET="moego"
CLOUDFRONT_DOMAIN="https://da2gvzglbnzm0.cloudfront.net"

# --- 脚本主逻辑 ---

# 检查输入参数是否为两个
if [ "$#" -ne 2 ]; then
    echo "错误: 需要提供两个参数。"
    echo "用法: $0 <本地文件路径> <远端S3路径>"
    exit 1
fi

# 将参数赋值给变量，增加可读性
LOCAL_FILE_PATH="$1"
REMOTE_S3_KEY="$2"

# 检查本地文件是否存在
if [ ! -f "$LOCAL_FILE_PATH" ]; then
    echo "错误: 本地文件不存在: '$LOCAL_FILE_PATH'"
    exit 1
fi

# 构造完整的 S3 目标路径
S3_FULL_PATH="s3://${S3_BUCKET}/${REMOTE_S3_KEY}"

# 打印将要执行的操作
echo "准备上传..."
echo "  -> 从: $LOCAL_FILE_PATH"
echo "  -> 到: $S3_FULL_PATH"
echo ""

# 执行 AWS CLI 上传命令
# --acl public-read 是 'read=uri=http://acs.amazonaws.com/groups/global/AllUsers' 的现代、标准写法
# --cache-control 'max-age=1' 设置缓存时间为1秒
aws s3 cp "$LOCAL_FILE_PATH" "$S3_FULL_PATH" --acl public-read --cache-control 'max-age=1'

# 检查上一条命令的退出状态码
# $? == 0 表示命令执行成功
if [ $? -eq 0 ]; then
    # 构造并打印最终的 URL
    FINAL_URL="${CLOUDFRONT_DOMAIN}/${REMOTE_S3_KEY}"
    echo ""
    echo "✅ 上传成功！"
    echo "访问 URL: ${FINAL_URL}"
else
    echo ""
    echo "❌ 上传失败。请检查 AWS CLI 配置、网络连接或权限。"
    exit 1
fi