
//   RAM : 0x1000_0xxx   (select 0x10, PSELx[0])
//   GPO : 0x2000_0xxx   (select 0x20, PSELx[1])
//   GPI : 0x2000_1xxx   (select 0x21, PSELx[2])


#define __IO volatile 


// MEMORY MAP 
#define GPO_BASE  (0x20000000u)
#define GPI_BASE  (0x20001000u)
#define GPIO_BASE (0x20002000u)
#define GPOA      ((GPO_t  *) GPO_BASE )
#define GPIB      ((GPI_t  *) GPI_BASE )
#define GPIOC     ((GPIO_t *) GPIO_BASE)

// SYSTEM DEFINE
#define SYS_ERROR (-1)
#define SYS_OK    (1)


typedef struct {
	__IO unsigned int DDR;
	__IO unsigned int ODR;
} GPO_t;


typedef struct {
	__IO unsigned int DDR;
	__IO unsigned int IDR;
} GPI_t;

typedef struct {
	__IO unsigned int DDR; // offset  address 00
	__IO unsigned int ODR; // offset  address 04
	__IO unsigned int IDR; // offset  address 08
} GPIO_t;



void delay_ms(int ms);
int  GPO_init(GPO_t *gpo, unsigned control);
int  GPI_init(GPI_t *gpi, unsigned control);
int  sys_init(void);


void GPO_write(GPO_t *gpo, unsigned control);
int GPI_read(GPI_t *gpi);



int main(void){
	//GPO
	int ret  = SYS_ERROR;

	ret = sys_init();
	if(ret != SYS_OK) {
		return SYS_ERROR;
	}


	GPO_write(GPOA,0xa5);
	delay_ms(10000);
	GPO_write(GPOA,0x00);


	while (1){

		GPO_write(GPOA,GPI_read(GPIB));
		delay_ms(500);
		GPO_write(GPOA,0x00);
		delay_ms(500);
	
	};


	return 0;

}


void delay_ms(int ms){


	// no op, 100Mhz  CPI = 4
	// 100 Mhz  1초에 100M 
	// 100M/3  ->  평균적으로 3cycle -> 1초 걸리게하면 100M/3				   
	
	int temp = 0;

	// CPI * 해당 명령어 개수(5) = 20cycle * 5000 = 10_0000 -> 10^5/10^8
	for (volatile int i = 0; i< ms*5000; i++){
		 temp ++;

	}

}


// IO, periphral system init function 

int GPO_init(GPO_t *gpo, unsigned control){
	int ret = SYS_ERROR ;   
	ret = gpo->DDR;    
	if (ret !=0x00)
		return SYS_ERROR;	
	gpo->DDR = control;
	return SYS_OK;
}

int GPI_init(GPI_t *gpi, unsigned control){
	int ret = SYS_ERROR ;
	ret     = gpi->DDR;    
	if (ret !=0x00)
		return SYS_ERROR;	
	gpi->DDR = control;
	return SYS_OK;
}

// 시스템을 전체 초기화 하는 기능의 함수 
int sys_init(void){
	
	int ret  = SYS_ERROR;
	int ret1 = SYS_ERROR;
	int ret2 = SYS_ERROR; 

	ret1 = GPO_init(GPOA,0xff);
	ret2 = GPI_init(GPIB,0xff);
	
	if(ret1 == SYS_ERROR ||ret2 == SYS_ERROR){ 
			ret = SYS_ERROR;
	}

 	else 	{
		ret = SYS_OK;
	}
	
	return ret;
}

//GPO write

void GPO_write(GPO_t *gpo, unsigned control){
	gpo->ODR = control; 
}

//GPI read 

int GPI_read(GPI_t *gpi){
	
	unsigned int o_switch;


	o_switch = gpi->IDR;
	
	return o_switch;


}






















































