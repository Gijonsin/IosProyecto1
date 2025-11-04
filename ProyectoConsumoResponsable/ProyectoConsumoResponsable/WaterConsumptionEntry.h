//  WaterConsumptionEntry.h

#import <Foundation/Foundation.h>

/*
 * CLASE: WaterConsumptionEntry
 * ============================
 * Esta clase representa UNA ENTRADA de consumo de agua.
 * Es como una "ficha" o "registro" que guarda:
 *   - Cuántos litros se consumieron
 *   - En qué fecha se consumieron
 * 
 * Es como anotar en un cuaderno:
 *   "30 de octubre: 50 litros"
 *   "31 de octubre: 75 litros"
 * 
 * Cada línea del cuaderno sería un objeto de esta clase.
 */

@interface WaterConsumptionEntry : NSObject <NSSecureCoding>

/*
 * PROPIEDADES (Datos que guarda cada entrada)
 * --------------------------------------------
 */

/*
 * date: La fecha en que se registró el consumo
 * ---------------------------------------------
 * NSDate es un objeto que representa una fecha y hora específica.
 * (strong) significa que este objeto se mantiene en memoria
 * mientras la entrada exista.
 */
@property (nonatomic, strong) NSDate *date;

/*
 * litersConsumed: Cantidad de litros consumidos
 * ----------------------------------------------
 * Un número decimal (double) que representa los litros.
 * (assign) se usa para tipos de datos simples como números.
 * Ejemplo: 25.5 litros
 */
@property (nonatomic, assign) double litersConsumed;

/*
 * INICIALIZADOR
 * -------------
 * Este método crea una nueva entrada con los datos proporcionados.
 * Es como llenar un formulario con información específica.
 */
- (instancetype)initWithLiters:(double)liters onDate:(NSDate *)date;

/*
 * NSSecureCoding
 * --------------
 * Este protocolo permite GUARDAR y CARGAR estos objetos de forma segura.
 * Es como poder guardar tus notas del cuaderno en un archivo,
 * y luego volver a leerlas tal como las escribiste.
 * 
 * "Secure" significa que lo hace de forma verificada y confiable.
 */

@end
