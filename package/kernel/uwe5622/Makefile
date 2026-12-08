#
# Unisoc UWE5622 / AW859A SDIO WiFi driver
#
# Board: Orange Pi Zero 3 (Allwinner H618)
#
# The driver is an out-of-tree vendor driver taken from the Allwinner BSP
# kernel (orangepi-xunlong/linux-orangepi, branch orange-pi-6.1-sun50iw9,
# drivers/net/wireless/uwe5622) and patched for mainline kernel API changes.
#
include $(TOPDIR)/rules.mk
include $(INCLUDE_DIR)/kernel.mk

PKG_NAME:=uwe5622
PKG_RELEASE:=1
PKG_LICENSE:=GPL-2.0-only
PKG_MAINTAINER:=ainnhuomiao

include $(INCLUDE_DIR)/package.mk

define KernelPackage/uwe5622
  SUBMENU:=Wireless Drivers
  TITLE:=Unisoc UWE5622 (AW859A) SDIO WiFi driver
  DEPENDS:=+kmod-cfg80211 +kmod-mmc +@TARGET_sunxi
  FILES:= \
	$(PKG_BUILD_DIR)/unisocwcn/uwe5622_bsp_sdio.ko \
	$(PKG_BUILD_DIR)/unisocwifi/sprdwl_ng.ko
  AUTOLOAD:=$(call AutoLoad,60,uwe5622_bsp_sdio sprdwl_ng)
endef

define KernelPackage/uwe5622/description
 Vendor WiFi driver for the Unisoc UWE5622 (AW859A) SDIO WiFi/BT chip,
 as found on the Orange Pi Zero 3 (Allwinner H618).
endef

define Build/Prepare
	$(INSTALL_DIR) $(PKG_BUILD_DIR)
	$(CP) ./src/* $(PKG_BUILD_DIR)/
endef

define Build/Configure
endef

define Build/Compile
	+$(KERNEL_MAKE) \
		M=$(PKG_BUILD_DIR)/unisocwcn \
		CONFIG_AW_WIFI_DEVICE_UWE5622=y \
		UNISOC_BSP_INCLUDE=$(PKG_BUILD_DIR)/unisocwcn/include \
		modules
	+$(KERNEL_MAKE) \
		M=$(PKG_BUILD_DIR)/unisocwifi \
		UNISOC_BSP_INCLUDE=$(PKG_BUILD_DIR)/unisocwcn/include \
		modules
endef

define KernelPackage/uwe5622/install
	$(INSTALL_DIR) $(1)/lib/firmware
	$(INSTALL_DATA) ./files/wcnmodem.bin $(1)/lib/firmware/wcnmodem.bin
endef

$(eval $(call KernelPackage,uwe5622))
