//  ConsumptionManager.m

#import "ConsumptionManager.h"
/*
 * Constantes de la aplicación
 * --------------------------
 * Umbral DIARIO de consumo de agua: 250 litros.
 * Si una persona consume más de esto en un día, la app mostrará una alerta.
 * 
 * Contexto: Según la OMS, el consumo promedio responsable es ~150-250 L/día/persona.
 */
static const double kDailyConsumptionThreshold = 250.0;

/*
 * ConsumptionDataDidUpdateNotification
 * ------------------------------------
 * Nombre de la notificación que se envía cuando los datos cambian.
 * Cualquier parte de la app puede "suscribirse" a esta notificación.
 */
NSString *const ConsumptionDataDidUpdateNotification = @"ConsumptionDataDidUpdateNotification";

/*
 * kConsumptionDataKey
 * -------------------
 * Clave usada para guardar/cargar datos en NSUserDefaults.
 * NSUserDefaults es como un "archivo de configuración" del sistema
 * donde podemos guardar datos simples de forma permanente.
 */
static NSString *const kConsumptionDataKey = @"WaterConsumptionEntries";

@implementation ConsumptionManager

/*
 * MÉTODO: sharedManager (SINGLETON)
 * =================================
 * Este método implementa el patrón Singleton.
 * Garantiza que solo exista UNA instancia del ConsumptionManager.
 * 
 * Funcionamiento:
 *   1. La primera vez que se llama, crea el objeto y carga los datos guardados
 *   2. Las siguientes veces, retorna el objeto ya creado
 * 
 * dispatch_once garantiza que el código solo se ejecute UNA VEZ,
 * incluso si se llama desde múltiples hilos simultáneamente (thread-safe).
 */
+(instancetype)sharedManager{
    static ConsumptionManager *sharedManager = nil; // Variable estática (persiste entre llamadas)
    static dispatch_once_t onceToken; // Token para garantizar ejecución única
    dispatch_once(&onceToken, ^{
        sharedManager = [[self alloc]init]; // Crear la instancia
        [sharedManager loadEntries]; // Cargar datos guardados
    });
    return sharedManager; // Retornar la instancia única
}

/*
 * MÉTODO: init
 * ============================
 * Este método se llama cuando se crea el objeto por primera vez.
 * Inicializa el array que contendrá todas las entradas.
 */
-(instancetype) init{
    self = [super init]; // Inicializar la clase padre
    if(self){
        // Crear un array mutable vacío para almacenar las entradas
        _allConsumptionEntries = [NSMutableArray array];
    }
    return self;
}

/*
 * MÉTODO: registerConsumption (REGISTRAR CONSUMO)
 * ===============================================
 * Este es el para AGREGAR un nuevo consumo de agua.
 * 
 * Parámetro:
 *   - liters: cantidad de litros a registrar (ejemplo: 50.0)
 * 
 */
-(void)registerConsumption:(double)liters{
    
    WaterConsumptionEntry *entryToUpdate = nil; // Entrada a actualizar (si existe)
    NSCalendar *calendar = [NSCalendar currentCalendar]; // Calendario para comparar fechas
    
    // PASO 1: Buscar una entrada existente para HOY
    for (WaterConsumptionEntry *entry in self.allConsumptionEntries) {
        if ([calendar isDateInToday:entry.date]) {
            entryToUpdate = entry; // Encontramos una entrada de hoy
            break; // Salir del bucle
        }
    }
    
    // PASO 2 o 3: Actualizar existente o crear nueva
    if (entryToUpdate) {
        // Si existe, ACUMULAR el nuevo consumo al valor existente
        entryToUpdate.litersConsumed += liters;
    } else {
        // Si NO existe, CREAR una nueva entrada con la fecha actual
        WaterConsumptionEntry *newEntry = [[WaterConsumptionEntry alloc] initWithLiters:liters onDate:[NSDate date]];
        [self.allConsumptionEntries addObject:newEntry]; // Agregar al array
    }
    
    // PASO 4: Ordenar las entradas por fecha (ascendente: más antiguas primero)
    NSSortDescriptor *sortDescriptor = [NSSortDescriptor sortDescriptorWithKey:@"date" ascending:YES];
    [self.allConsumptionEntries sortUsingDescriptors:@[sortDescriptor]];

    // PASO 5: Guardar en disco (persistencia)
    [self saveEntries];
    
    // PASO 6: Notificar que los datos cambiaron
    [[NSNotificationCenter defaultCenter]postNotificationName:ConsumptionDataDidUpdateNotification object:nil];
}

/*
 * MÉTODO: saveEntries (GUARDAR DATOS)
 * ===================================
 * Guarda TODAS las entradas de consumo en el disco de forma permanente.
 * Si hay un error, lo registra en la consola.
 */
-(void)saveEntries{
    NSError *error = nil;
    
    // Convertir el array de objetos en datos binarios usando NSKeyedArchiver
    // requiringSecureCoding:YES garantiza seguridad adicional
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:self.allConsumptionEntries requiringSecureCoding:YES error:&error];
    
    if(data && !error){
        // Si la conversión fue exitosa, guardar en NSUserDefaults
        [[NSUserDefaults standardUserDefaults] setObject:data forKey:kConsumptionDataKey];
        [[NSUserDefaults standardUserDefaults] synchronize]; // Forzar escritura en disco
    } else {
        // Si hubo un error, mostrarlo en la consola
        NSLog(@"Error al guardar datos %@",error.localizedDescription);
    }
}

/*
 * MÉTODO: loadEntries (CARGAR DATOS)
 * ==================================
 * Carga las entradas de consumo guardadas previamente en el disco.
 * Este método se llama automáticamente cuando se crea el ConsumptionManager.
 */
-(void)loadEntries{
    // Leer los datos guardados en NSUserDefaults
    NSData *data = [[NSUserDefaults standardUserDefaults]objectForKey:kConsumptionDataKey];
    
    if(data){
        NSError *error = nil;
        
        // Especificar qué tipos de objetos se pueden cargar (seguridad)
        NSSet *allowedClasses = [NSSet setWithObjects:[NSArray class], [WaterConsumptionEntry class], [NSDate class], nil];
        
        // Convertir los datos binarios de vuelta a objetos
        NSArray<WaterConsumptionEntry *> *loadedEntries = [NSKeyedUnarchiver unarchivedObjectOfClasses:allowedClasses fromData:data error:&error];
        
        if(loadedEntries && !error){
            // Ordenar las entradas por fecha
            NSSortDescriptor *sortDescriptor = [NSSortDescriptor sortDescriptorWithKey:@"date" ascending:YES];
            [self.allConsumptionEntries setArray:[loadedEntries sortedArrayUsingDescriptors:@[sortDescriptor]]];
            
        } else {
            // Si hubo un error, mostrarlo en la consola
            NSLog(@"Error al cargar los datos %@", error.localizedDescription);
        }
    }
}

/*
 * MÉTODO: getTotalConsumptionForToday (CONSUMO DE HOY)
 * ====================================================
 * Calcula el TOTAL de litros consumidos el día de HOY.
 * Retorna: Número decimal con el total de litros de hoy (ejemplo: 125.5)
 */
-(double)getTotalConsumptionForToday {
    NSCalendar *calendar = [NSCalendar currentCalendar]; // Calendario para comparar fechas
    double totalToday = 0.0; // Acumulador
    
    // Recorrer todas las entradas
    for(WaterConsumptionEntry *entry in self.allConsumptionEntries){
        if([calendar isDateInToday:entry.date]){ // Si la entrada es de hoy
            totalToday += entry.litersConsumed; // Sumar los litros
        }
    }
    return totalToday; // Retornar el total
}

/*
 * MÉTODO: isConsumptionOverThresholdForToday (VERIFICAR UMBRAL)
 * =============================================================
 * Verifica si el consumo de HOY excedió un umbral dado.
 * 
 * Parámetro:
 *   - threshold: límite a verificar (ejemplo: 250.0 litros)
 * 
 * Retorna:
 *   YES si se excedió el umbral, NO si está dentro del límite.
 */
-(BOOL)isConsumptionOverThresholdForToday:(double)threshold{
    return [self getTotalConsumptionForToday] >= threshold;
}

/*
 * MÉTODO: getConsumptionSummaryForLastDays (RESUMEN POR DÍAS)
 * ===========================================================
 * Genera un RESUMEN del consumo de los últimos N días.
 * 
 * Parámetro:
 *   - days: número de días a consultar (7 = semanal, 30 = mensual)
 *
 * Retorna:
 *   Diccionario donde la clave es la fecha en formato "dd/MM"
 *   y el valor es el total de litros consumidos ese día.
 * 
 * Este diccionario se usa para dibujar las gráficas de barras.
 */
- (NSDictionary<NSString *,NSNumber *> *)getConsumptionSummaryForLastDays:(NSInteger)days{
    NSMutableDictionary *summary = [NSMutableDictionary dictionary]; // Diccionario resultado
    NSCalendar *calendar = [NSCalendar currentCalendar]; // Calendario
    
    // Obtener la fecha de HOY (inicio del día, sin hora)
    NSDate *today = [calendar startOfDayForDate:[NSDate date]];
    
    // Calcular la fecha de INICIO (hoy - N días)
    NSDateComponents *offset = [[NSDateComponents alloc]init];
    offset.day = -(days - 1); // Restar días (ejemplo: -6 para última semana)
    NSDate *startDate = [calendar dateByAddingComponents:offset toDate:today options:0];
    
    // Crear un formateador para convertir fechas a texto "dd/MM"
    NSDateFormatter *dayFormatter = [[NSDateFormatter alloc] init];
    [dayFormatter setDateFormat:@"dd/MM"]; // Formato: día/mes (ejemplo: "30/10")
    
    // Recorrer todas las entradas de consumo
    for(WaterConsumptionEntry *entry in self.allConsumptionEntries){
        // Solo considerar entradas desde la fecha de inicio
        if([entry.date compare:startDate] != NSOrderedAscending) {
            // Convertir la fecha de la entrada a formato "dd/MM"
            NSString *dayKey = [dayFormatter stringFromDate:entry.date];
            
            // Obtener el total actual de ese día (0.0 si no existe)
            double currentTotal = [summary[dayKey] doubleValue];
            
            // Sumar los litros de esta entrada al total del día
            summary[dayKey] = @(currentTotal + entry.litersConsumed);
        }
    }
    
    // Retornar una copia inmutable del diccionario
    return [summary copy];
}

/*
 * MÉTODO: getWaterSavingRecommendation (RECOMENDACIONES)
 * ======================================================
 * Retorna una RECOMENDACIÓN ALEATORIA para ahorrar agua.
 * 
 * Se usa para educar al usuario sobre buenos hábitos de consumo.
 */
+(NSString *)getWaterSavingRecommendation {
    // Array con recomendaciones prácticas
    NSArray *recommendations = @[
        @"Revisa y repara las fugas en grifos y tuberias, pueden ahorrar cientos de litros al dia!",
        @"Cierra el grifo mientras te cepillas los dientes o te afeitas.",
        @"Ducha corta: Intenta no durar mas de 5 minutos en la ducha.",
        @"Utiliza la lavadora y el lavavajillas solo cuando esten completamente llenos.",
        @"Recoge el agua de lluvia para regar las plantas o limpiar el patio."
    ];
    
    // Elegir un índice aleatorio y retornar esa recomendación
    return recommendations[arc4random_uniform((u_int32_t)recommendations.count)];
}

/*
 * MÉTODO: clearAllConsumptionData (BORRAR TODO)
 * =============================================
 * ELIMINA TODOS los datos de consumo de la aplicación.
 * 
 * PRECAUCIÓN: Esta acción es IRREVERSIBLE.
 * Se usa cuando el usuario presiona el botón "Borrar Datos".
 */
- (void)clearAllConsumptionData {
    // Paso 1: Limpiar el array en memoria
    [self.allConsumptionEntries removeAllObjects];
    
    // Paso 2: Eliminar de NSUserDefaults (persistencia)
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:kConsumptionDataKey];
    [[NSUserDefaults standardUserDefaults] synchronize]; // Forzar escritura
    
    // Paso 3: Notificar a la interfaz para que se actualice
    [[NSNotificationCenter defaultCenter] postNotificationName:ConsumptionDataDidUpdateNotification object:nil];
    
    // Mensaje de confirmación en la consola
    NSLog(@"[ConsumptionManager] Todos los datos de consumo han sido borrados.");
}

@end
