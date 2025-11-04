//  WaterConsumptionEntry.m

#import "WaterConsumptionEntry.h"

/*
 * IMPLEMENTACIÓN: WaterConsumptionEntry
 * =====================================
 */

@implementation WaterConsumptionEntry

/*
 * MÉTODO: initWithLiters:onDate:
 * ===============================
 * Este es el CONSTRUCTOR de la clase. Crea un nuevo objeto WaterConsumptionEntry.
 * 
 * Parámetros:
 *   - liters: cantidad de litros a registrar (ejemplo: 50.0)
 *   - date: fecha del consumo (ejemplo: hoy)
 * 
 * Proceso:
 *   1. Llama al constructor de la clase padre (NSObject)
 *   2. Si se creó correctamente, asigna los valores
 *   3. Retorna el objeto creado
 */
-(instancetype)initWithLiters:(double)liters onDate:(NSDate *)date{
    self = [super init]; 
    if(self){ 
        _litersConsumed = liters; 
        _date = date; 
    }
    return self; // Retornar el objeto creado
}

#pragma mark - NSCoding Protocol
/*
 * NOTA: Los métodos a continuación implementan el protocolo NSSecureCoding.
 * Esto permite GUARDAR (serializar) y CARGAR (deserializar) estos objetos.
 * Es como convertir tus datos en un formato que puede guardarse en un archivo.
 */

/*
 * MÉTODO: encodeWithCoder
 * =======================
 * Este método GUARDA (codifica) el objeto en un formato que puede almacenarse.
 * 
 * Es como empacar una caja:
 *   - Pones la fecha en un compartimento etiquetado "date"
 *   - Pones los litros en un compartimento etiquetado "litersConsumed"
 * 
 * El coder es quien se encarga de empacar todo correctamente.
 */
-(void)encodeWithCoder:(NSCoder *)coder{
    [coder encodeObject:self.date forKey:@"date"]; // Guardar la fecha
    [coder encodeDouble:self.litersConsumed forKey:@"litersConsumed"]; // Guardar los litros
}

/*
 * MÉTODO: initWithCoder
 * =====================
 * Este método CARGA (decodifica) un objeto que fue guardado anteriormente.
 * 
 * Es como abrir una caja empacada:
 *   - Sacas la fecha del compartimento "date"
 *   - Sacas los litros del compartimento "litersConsumed"
 * 
 * El coder es quien se encarga de desempacar todo correctamente.
 */
-(instancetype)initWithCoder:(NSCoder *)coder{
    self = [super init]; // Inicializar la clase padre
    if(self){ // Si se inicializó correctamente
        // Recuperar la fecha guardada
        _date = [coder decodeObjectOfClass:[NSDate class] forKey:@"date"];
        
        // Recuperar los litros guardados
        _litersConsumed = [coder decodeDoubleForKey:@"litersConsumed"];
    }
    return self; // Retornar el objeto reconstruido
}

/*
 * MÉTODO: supportsSecureCoding
 * ============================
 * Este método indica que esta clase soporta "codificación segura".
 * 
 * "Segura" significa que cuando se carga un objeto, se verifica
 * que realmente sea del tipo esperado (WaterConsumptionEntry)
 * y no un objeto malicioso o incorrecto.
 * 
 * Es como tener un sello de seguridad en un paquete.
 */
+(BOOL)supportsSecureCoding{
    return YES;
}

@end
