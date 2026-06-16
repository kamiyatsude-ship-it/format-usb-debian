#!/bin/bash

# このスクリプトはDebian 13でUSBドライブをフォーマットするために使用されます。
# 警告: 間違ったデバイスを指定すると、データが失われる可能性があります。
# 続行する前に、正しいUSBドライブが選択されていることを確認してください。

echo "Debian 13でUSBドライブをフォーマットするためのスクリプト"
echo "---------------------------------------------------"

# すべてのブロックデバイスを一覧表示
echo "利用可能なブロックデバイス:"
lsblk

# フォーマットするUSBドライブのパスをユーザーに尋ねる
read -p "フォーマットするUSBドライブのパスを入力してください (例: /dev/sdX): " usb_device

# デバイスが有効なブロックデバイスであることを確認
if [ ! -b "$usb_device" ]; then
    echo "エラー: $usb_device は有効なブロックデバイスではありません。スクリプトを終了します。"
    exit 1
fi

# ユーザーに確認を求める
read -p "本当に $usb_device をフォーマットしますか？これにより、すべてのデータが失われます。(y/N): " confirm

if [[ "$confirm" =~ ^[yY]$ ]]; then
    echo "$usb_device をフォーマットしています..."

    # 既存のパーティションテーブルを消去
    echo "既存のパーティションテーブルを消去中..."
    sudo dd if=/dev/zero of=$usb_device bs=1M count=1

    # 新しいGPTパーティションテーブルを作成
    echo "新しいGPTパーティションテーブルを作成中..."
    sudo parted -s $usb_device mklabel gpt

    # 新しいパーティションを作成 (例: 全容量を占める単一のFAT32パーティション)
    echo "新しいFAT32パーティションを作成中..."
    sudo parted -s -a opt $usb_device mkpart primary fat32 0% 100%
    sudo mkfs.vfat -F 32 ${usb_device}1

    echo "USBドライブ $usb_device はFAT32として正常にフォーマットされました。"
else
    echo "フォーマットはキャンセルされました。"
fi
