//  GraphView.h

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

/*
 * CLASE: GraphView
 * ================
 * Esta clase es responsable de DIBUJAR las gráficas de barras
 * que muestran el consumo de agua.
 * 
 * Es una subclase de NSView, lo que significa que es un componente
 * visual personalizado que podemos colocar en la interfaz.
 */

@interface GraphView : NSView

/*
 * PROPIEDAD: dataToDisplay
 * =========================
 * Diccionario que contiene los datos a mostrar en la gráfica.
 * 
 * Estructura:
 *   - CLAVE (NSString): Fecha en formato "dd/MM" (ejemplo: "30/10")
 *   - VALOR (NSNumber): Litros consumidos ese día (ejemplo: @75.5)
 *
 * Cuando se asigna un nuevo valor, la gráfica se redibuja automáticamente.
 */
@property (nonatomic, strong) NSDictionary<NSString *, NSNumber *> *dataToDisplay;

/*
 * PROPIEDAD: graphTitle
 * =====================
 * Título que se muestra en la parte superior de la gráfica.
*
 * Cuando se asigna un nuevo título, la gráfica se redibuja automáticamente.
 */
@property (nonatomic, strong) NSString *graphTitle;

/*
 * PROPIEDAD: isWeekly
 * ===================
 * Indica si la gráfica es SEMANAL (7 días) o MENSUAL (30 días).
 *
 * Esta propiedad afecta cómo se calcula el tope de la gráfica
 * y si se muestra la línea de umbral.
 * 
 * Cuando se cambia, la gráfica se redibuja automáticamente.
 */
@property (nonatomic, assign) BOOL isWeekly;

@end

NS_ASSUME_NONNULL_END
