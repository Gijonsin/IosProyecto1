//  ConsumptionManager.h

#import <Foundation/Foundation.h>
#import "WaterConsumptionEntry.h"
NS_ASSUME_NONNULL_BEGIN

/*
 * NOTIFICACIÓN GLOBAL
 * Esta es una "señal" que se envía a toda la app cuando los datos cambian.
 * Es como un anuncio por altavoz: "¡Los datos han sido actualizados!"
 * Cualquier parte de la app que esté "escuchando" puede reaccionar.
 */
extern NSString *const ConsumptionDataDidUpdateNotification;

/*
 * CLASE: ConsumptionManager
 * =========================
 * Esta es la clase MÁS IMPORTANTE de la aplicación.
 * Es el "cerebro" que gestiona TODOS los datos de consumo de agua.
 * 
 * Funciones principales:
 *   1. Guardar nuevos consumos de agua
 *   2. Almacenar el historial completo
 *   3. Calcular estadísticas (consumo de hoy, semanal, mensual)
 *   4. Persistir datos (guardar en el disco para que no se pierdan)
 *   5. Proporcionar recomendaciones de ahorro
 * 
 * PATRÓN SINGLETON:
 * -----------------
 * Esta clase usa el patrón "Singleton", lo que significa que
 * solo existe UNA ÚNICA INSTANCIA en toda la aplicación.
 * Es como tener un único "libro de registros" que todos consultan.
 * 
 * Para acceder a él, usamos: [ConsumptionManager sharedManager]
 */

@interface ConsumptionManager : NSObject

/*
 * PROPIEDAD: allConsumptionEntries
 * ================================
 * Este es un ARRAY (lista) que contiene TODAS las entradas de consumo.
 * Cada elemento es un objeto WaterConsumptionEntry.
 * 
 * Es como tener una lista de todas las anotaciones del cuaderno:
 *   [0] -> 30/10: 50 litros
 *   [1] -> 31/10: 75 litros
 *   [2] -> 01/11: 100 litros
 *   etc.
 * 
 * NSMutableArray significa que es una lista MODIFICABLE (podemos agregar/eliminar).
 */
@property (nonatomic, strong) NSMutableArray<WaterConsumptionEntry *> *allConsumptionEntries;

/*
 * MÉTODO: sharedManager
 * =====================
 * Este método retorna la ÚNICA INSTANCIA del ConsumptionManager.
 * La primera vez que se llama, crea el objeto.
 * Las siguientes veces, retorna el mismo objeto creado.
 * 
 * Es como pedir "el libro de registros": siempre te dan el mismo.
 */
+ (instancetype)sharedManager;

/*
 * MÉTODO: registerConsumption
 * ===========================
 * Registra un nuevo consumo de agua.
 * 
 * Parámetro:
 *   - liters: cantidad de litros a registrar (ejemplo: 50.0)
 * 
 */
-(void)registerConsumption:(double)liters;

/*
 * MÉTODO: getConsumptionSummaryForLastDays
 * ========================================
 * Calcula un RESUMEN del consumo de los últimos N días.
 * 
 * Parámetro:
 *   - days: número de días a consultar (7 para semanal, 30 para mensual)
 * 
 * Retorna:
 *   Un diccionario (mapa) donde:
 *     - La CLAVE es la fecha en formato "dd/MM" (ejemplo: "30/10")
 *     - El VALOR es el total de litros consumidos ese día
 * 
 * Ejemplo de retorno:
 *   @{
 *     @"30/10": @50.0,
 *     @"31/10": @75.0,
 *     @"01/11": @100.0
 *   }
 * 
 * Este diccionario se usa para dibujar las gráficas.
 */
-(NSDictionary<NSString *, NSNumber *> *)getConsumptionSummaryForLastDays:(NSInteger)days;

/*
 * MÉTODO: getTotalConsumptionForToday
 * ===================================
 * Calcula el TOTAL de litros consumidos el día de HOY.
 * 
 * Retorna:
 *   Un número decimal con el total de litros (ejemplo: 125.5)
 * 
 * Se usa para mostrar alertas y verificar si se pasó el umbral.
 */
-(double)getTotalConsumptionForToday;

/*
 * MÉTODO: isConsumptionOverThresholdForToday
 * ==========================================
 * Verifica si el consumo de HOY excede un umbral específico.
 * 
 * Parámetro:
 *   - threshold: el límite a verificar (ejemplo: 250.0 litros)
 * 
 * Retorna:
 *   YES si se excedió el umbral, NO si todavía está dentro del límite.
 * 
 * Se usa para mostrar alertas rojas al usuario.
 */
-(BOOL)isConsumptionOverThresholdForToday:(double)threshold;

/*
 * MÉTODO: getWaterSavingRecommendation
 * ====================================
 * Retorna un CONSEJO aleatorio para ahorrar agua.
 * 
 * Es un método de CLASE (+ en lugar de -), lo que significa
 * que no se necesita una instancia para llamarlo.
 * 
 * Retorna:
 *   Un texto con un consejo práctico (ejemplo: "Cierra el grifo al cepillarte")
 */
+ (NSString *)getWaterSavingRecommendation;

/*
 * MÉTODO: clearAllConsumptionData
 * ===============================
 * BORRA TODOS los datos de consumo (historial completo).
 * 
 * Funcionamiento:
 *   1. Vacía el array de entradas en memoria
 *   2. Elimina los datos guardados en el disco
 *   3. Envía una notificación para actualizar la interfaz
 * 
 * PRECAUCIÓN: Esta acción es IRREVERSIBLE.
 * Se usa cuando el usuario presiona el botón "Borrar Datos".
 */
-(void)clearAllConsumptionData;

@end

NS_ASSUME_NONNULL_END
