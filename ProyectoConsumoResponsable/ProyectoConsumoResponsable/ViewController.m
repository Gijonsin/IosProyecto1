//  ViewController.m

#import "ViewController.h"
#import "ConsumptionManager.h"
#import "GraphView.h" // Aseguramos que la clase esté disponible para el casting

/*
 * CONSTANTE LOCAL
 * ===============
 * Esta constante define el umbral diario de consumo (250 litros).
 * Se usa para determinar si mostrar alerta roja o mensaje verde.
 */
static const double kDailyConsumptionThreshold = 250.0;

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad]; // Siempre llamar al método de la clase padre
    
    // SUSCRIBIRSE a notificaciones de cambios en los datos
    [[NSNotificationCenter defaultCenter] addObserver:self 
                                             selector:@selector(updateUI) 
                                                 name:ConsumptionDataDidUpdateNotification 
                                               object:nil];
    
    // Actualizar la interfaz por primera vez
    [self updateUI];
}

/*
 * MÉTODO: dealloc
 * ===============
 * Este método se llama cuando el ViewController está a punto de ser destruido
 * (eliminado de la memoria).
 * 
 * Es IMPORTANTE des-suscribirse de las notificaciones aquí para evitar
 * que el sistema intente enviar notificaciones a un objeto que ya no existe
 * (lo cual causaría un crash).
 * 
 * Es como darse de baja de un canal cuando ya no lo quieres seguir.
 */
-(void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

/*
 * ACCIÓN: registerConsumptionAction
 * ==================================
 * Se ejecuta cuando el usuario presiona el botón "Registrar Consumo".
 * 
 * Parámetro:
 *   - sender: el objeto que disparó la acción (el botón)
 */
- (IBAction)registerConsumptionAction:(id)sender {
    // Leer el valor del campo de texto y convertirlo a número decimal
    double liters = self.litersInputTextField.doubleValue;
    
    // Validar que sea un número positivo
    if(liters > 0.0){
        // VÁLIDO: Registrar el consumo
        [[ConsumptionManager sharedManager] registerConsumption:liters];
        
        // Limpiar el campo de texto para el siguiente registro
        self.litersInputTextField.stringValue = @"";
    } else {
        // INVÁLIDO: Mostrar mensaje de error
        self.alertMessageLabel.stringValue = @"Error: Por favor, ingresa una cantidad de litros valida.";
        self.alertMessageLabel.textColor = [NSColor orangeColor]; // Color naranja
    }
}

/*
 * MÉTODO: updateUI
 * ================
 * Este método actualiza TODA la interfaz de usuario con los datos actuales.
 * 
 * Se llama en dos momentos:
 *   1. Cuando la vista se carga por primera vez (viewDidLoad)
 *   2. Cada vez que los datos cambian (notificación)
 * 
 */
-(void)updateUI{
    // PASO 1: ACTUALIZAR LAS GRÁFICAS
    
    // Obtener los datos de consumo de los últimos 7 días (semanal)
    NSDictionary *weeklyData = [[ConsumptionManager sharedManager] getConsumptionSummaryForLastDays:7];
    
    // Obtener los datos de consumo de los últimos 30 días (mensual)
    NSDictionary *monthlyData = [[ConsumptionManager sharedManager] getConsumptionSummaryForLastDays:30];
    
    // Configurar la GRÁFICA SEMANAL
    // El NSBox contiene un GraphView como contentView.
    // Lo casteamos al tipo correcto para poder usarlo.
    GraphView *weeklyGraphView = (GraphView *)self.weeklyGraphBox.contentView;
    weeklyGraphView.dataToDisplay = weeklyData; // Asignar datos
    weeklyGraphView.graphTitle = @"Consumo Semanal de Agua"; // Título
    weeklyGraphView.isWeekly = YES; // Indicar que es gráfica semanal (umbral de 250L)
    
    // Configurar la GRÁFICA MENSUAL
    GraphView *monthlyGraphView = (GraphView *)self.monthlyGraphBox.contentView;
    monthlyGraphView.dataToDisplay = monthlyData; // Asignar datos
    monthlyGraphView.graphTitle = @"Consumo Mensual de Agua (30 días)"; // Título
    monthlyGraphView.isWeekly = NO; // Indicar que NO es gráfica semanal (umbral diferente)
    
    // PASO 2: ACTUALIZAR MENSAJE DE ALERTA
    
    // Obtener el consumo total del día de hoy
    double totalToday = [[ConsumptionManager sharedManager] getTotalConsumptionForToday];
    
    // Verificar si se excedió el umbral de 250 litros
    if([[ConsumptionManager sharedManager] isConsumptionOverThresholdForToday:kDailyConsumptionThreshold]){
        // CASO 1: ALERTA - Se excedió el umbral
        // Mostrar mensaje en ROJO con advertencia
        self.alertMessageLabel.stringValue = [NSString stringWithFormat:
            @"¡ALERTA! %.1f L hoy. Has excedido el umbral de %.1f litros. ¡Reduce el consumo!", 
            totalToday, 
            kDailyConsumptionThreshold];
        self.alertMessageLabel.textColor = [NSColor redColor]; // Color ROJO
    } else {
        // CASO 2: EXCELENTE - Dentro del límite
        // Mostrar mensaje en VERDE con felicitación
        self.alertMessageLabel.stringValue = [NSString stringWithFormat:
            @"Consumo de hoy: %.1f L. ¡EXCELENTE! Tu meta es mantenerte bajo de %.1f litros.", 
            totalToday, 
            kDailyConsumptionThreshold];
        self.alertMessageLabel.textColor = [NSColor colorWithRed:0.0 green:0.5 blue:0.0 alpha:1.0]; // Color VERDE
    }
    
    // PASO 3: ACTUALIZAR RECOMENDACIÓN
    
    // Obtener una recomendación aleatoria y mostrarla
    self.recommendationLabel.stringValue = [ConsumptionManager getWaterSavingRecommendation];
}

/*
 * ACCIÓN: clearDataAction
 * =======================
 * Se ejecuta cuando el usuario presiona el botón "Borrar Datos".
 * 
 * PRECAUCIÓN: Esta acción es IRREVERSIBLE.
 * 
 */
- (IBAction)clearDataAction:(id)sender {
    // Llamar al Manager para borrar todos los datos
    [[ConsumptionManager sharedManager] clearAllConsumptionData];
    
    // Mostrar mensaje de confirmación al usuario
    self.alertMessageLabel.stringValue = @"¡Historial de consumo borrado!";
    self.alertMessageLabel.textColor = [NSColor orangeColor]; // Color NARANJA
}

@end
