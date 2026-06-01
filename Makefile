# 1. 定义你想要的最终模块名称（决定了生成 my_epaper.ko）
obj-m := my_epaper.o

# 2. 告诉构建系统，my_epaper.o 是由 panel-ssd16xx.o 编译生成的
my_epaper-y := panel-ssd16xx.o

KDIR ?= /lib/modules/$(KERNELRELEASE)/build
PWD := $(shell pwd)

all:
	$(MAKE) -C $(KDIR) M=$(PWD) modules

clean:
	$(MAKE) -C $(KDIR) M=$(PWD) clean
